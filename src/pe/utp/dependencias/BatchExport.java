package pe.utp.dependencias;

import java.nio.file.*;
import java.util.*;
import java.nio.charset.StandardCharsets;

/** Exporta grafos usando los directorios de alcance definidos para el estudio. */
public final class BatchExport {
    private record Repo(String name, String relativePath, int expectedNodes, int expectedEdges) {}

    private static final List<Repo> REPOS = List.of(
        new Repo("express", "express/lib", 6, 6),
        new Repo("axios", "axios/lib", 73, 184),
        new Repo("redux", "redux/src", 17, 38),
        new Repo("zustand", "zustand/src", 15, 21),
        new Repo("core", "core/packages/runtime-core/src", 65, 444),
        new Repo("execa", "execa/lib", 110, 300),
        new Repo("eslint", "eslint/lib", 389, 664),
        new Repo("webpack", "webpack/lib", 829, 3460)
    );

    public static void main(String[] args) throws Exception {
        if (args.length < 2) {
            System.err.println("Uso: BatchExport <carpeta-repositorios> <carpeta-salida>");
            System.exit(2);
        }
        Path base = Path.of(args[0]).toAbsolutePath().normalize();
        Path out = Path.of(args[1]).toAbsolutePath().normalize();
        Files.createDirectories(out);
        GraphIO io = new GraphIO();
        GraphAnalyzer analyzer = new GraphAnalyzer();
        List<String> summary = new ArrayList<>();
        summary.add("repositorio,alcance,nodos_obtenidos,aristas_obtenidas,nodos_esperados,aristas_esperadas,coincide,estado");
        int failures = 0;

        for (Repo repo : REPOS) {
            Path root = base.resolve(repo.relativePath()).normalize();
            System.out.println("\n===== " + repo.name() + " | " + repo.relativePath() + " =====");
            if (!Files.isDirectory(root)) {
                System.out.println("[ERROR] No existe la carpeta: " + root);
                summary.add(repo.name() + "," + repo.relativePath() + ",0,0," + repo.expectedNodes() + "," + repo.expectedEdges() + ",NO,NO_EXISTE_CARPETA");
                failures++;
                continue;
            }
            try {
                Graph graph = io.fromSourceDirectory(root);
                GraphAnalyzer.Result result = analyzer.analyze(graph);
                Path dest = out.resolve(repo.name());
                Files.createDirectories(dest);
                Path json = dest.resolve("informe_dependencias.json");
                Path csv = dest.resolve("grafo_dependencias.csv");
                io.exportReport(graph, result, json);
                io.exportEdges(graph, csv);
                boolean match = graph.size() == repo.expectedNodes() && graph.edgeCount() == repo.expectedEdges();
                String status = match ? "COINCIDE" : "REVISAR_ALCANCE_O_RESOLUCION";
                System.out.printf(Locale.ROOT,
                    "Nodos: %d (esperados %d) | Aristas: %d (esperadas %d) | %s%n",
                    graph.size(), repo.expectedNodes(), graph.edgeCount(), repo.expectedEdges(), status);
                summary.add(repo.name() + "," + repo.relativePath() + "," + graph.size() + "," + graph.edgeCount() + "," + repo.expectedNodes() + "," + repo.expectedEdges() + "," + (match ? "SI" : "NO") + "," + status);
                if (!match) failures++;
            } catch (Exception ex) {
                System.out.println("[ERROR] " + ex.getMessage());
                summary.add(repo.name() + "," + repo.relativePath() + ",0,0," + repo.expectedNodes() + "," + repo.expectedEdges() + ",NO,ERROR");
                failures++;
            }
        }
        Files.write(out.resolve("resumen_validacion_grafos.csv"), summary, StandardCharsets.UTF_8);
        System.out.println("\nResumen: " + out.resolve("resumen_validacion_grafos.csv"));
        System.out.println("Repositorios que requieren revisión: " + failures);
        // Se deja terminar con código 0 para conservar todos los resultados y el resumen,
        // incluso si algún repositorio todavía no coincide con el baseline.
    }
}
