'use strict';
const fs = require('fs');
const path = require('path');
const ts = require('typescript');

const root = path.resolve(process.argv[2] || '.');
const outDir = path.resolve(process.argv[3] || path.join(root, 'ast-results'));
fs.mkdirSync(outDir, { recursive: true });
const extensions = ['.ts','.tsx','.js','.jsx','.mjs','.cjs'];
const excludedParts = new Set(['node_modules','.git','dist','coverage','__tests__','__mocks__','test','tests']);
const files = [];
function walk(dir) {
  for (const ent of fs.readdirSync(dir, {withFileTypes:true})) {
    if (ent.isDirectory()) { if (!excludedParts.has(ent.name)) walk(path.join(dir,ent.name)); continue; }
    if (!ent.isFile()) continue;
    const p=path.join(dir,ent.name), rel=path.relative(root,p).split(path.sep).join('/');
    if (extensions.includes(path.extname(ent.name).toLowerCase()) && !/\.d\.ts$/i.test(ent.name) && !/\.(test|spec)\./i.test(ent.name)) files.push(p);
  }
}
walk(root); files.sort();
const fileSet = new Set(files.map(p=>path.resolve(p)));
const rows=[];
function resolveRelative(from, spec) {
  if (!spec.startsWith('.')) return '';
  const base=path.resolve(path.dirname(from),spec), candidates=[base];
  for (const ext of extensions) candidates.push(base+ext);
  for (const ext of extensions) candidates.push(path.join(base,'index'+ext));
  for (const c of candidates) if (fileSet.has(path.resolve(c))) return path.relative(root,c).split(path.sep).join('/');
  return '';
}
for (const file of files) {
  const text=fs.readFileSync(file,'utf8');
  const kind=/\.tsx?$/.test(file)?ts.ScriptKind.TS:ts.ScriptKind.JS;
  const sf=ts.createSourceFile(file,text,ts.ScriptTarget.Latest,true,kind);
  const source=path.relative(root,file).split(path.sep).join('/');
  function add(node,spec,category,typeOnly=false) {
    const rel=spec.startsWith('.');
    const resolved=rel?resolveRelative(file,spec):'';
    rows.push({source,specifier:spec,category,typeOnly:typeOnly?'true':'false',relative:rel?'true':'false',resolved:resolved?'true':'false',target:resolved,external:rel?'false':'true'});
  }
  function visit(node) {
    if (ts.isImportDeclaration(node) || ts.isExportDeclaration(node)) {
      const spec=node.moduleSpecifier && ts.isStringLiteralLike(node.moduleSpecifier)?node.moduleSpecifier.text:'';
      if(spec){
        const clause=node.importClause;
        const typeOnly=!!(clause&&clause.isTypeOnly) || !!(node.isTypeOnly);
        add(node,spec,ts.isImportDeclaration(node)?'import':'reexport',typeOnly);
      }
    } else if (ts.isImportEqualsDeclaration(node) && ts.isExternalModuleReference(node.moduleReference) && node.moduleReference.expression && ts.isStringLiteralLike(node.moduleReference.expression)) {
      add(node,node.moduleReference.expression.text,'import_equals',false);
    } else if (ts.isCallExpression(node) && node.arguments.length===1 && ts.isStringLiteralLike(node.arguments[0])) {
      if(node.expression.kind===ts.SyntaxKind.ImportKeyword) add(node,node.arguments[0].text,'dynamic_import',false);
      else if(ts.isIdentifier(node.expression)&&node.expression.text==='require') add(node,node.arguments[0].text,'require',false);
    }
    ts.forEachChild(node,visit);
  }
  visit(sf);
}
const counts={filesParsed:files.length,declarations:rows.length,relative:0,resolved:0,unresolved:0,external:0,typeOnly:0,dynamicImport:0,require:0,reexport:0,importEquals:0};
for(const r of rows){if(r.relative==='true'){counts.relative++;if(r.resolved==='true')counts.resolved++;else counts.unresolved++;}else counts.external++;if(r.typeOnly==='true')counts.typeOnly++;if(r.category==='dynamic_import')counts.dynamicImport++;if(r.category==='require')counts.require++;if(r.category==='reexport')counts.reexport++;if(r.category==='import_equals')counts.importEquals++;}
const summary={tool:'TypeScript Compiler API',typescriptVersion:ts.version,root,scope:'JS/TS source files; excludes node_modules, .git, dist, coverage, test directories, .d.ts, .test and .spec files',limitations:['No tsconfig path-alias or package-exports resolution','Computed imports and non-literal require/import calls are not inventoried','Relative resolution uses extensions and index files listed in audit.js','This audit is not a complete runtime dependency oracle'],...counts};
fs.writeFileSync(path.join(outDir,'ast_summary.json'),JSON.stringify(summary,null,2));
const cols=['source','specifier','category','typeOnly','relative','resolved','target','external'];
const q=v=>'"'+String(v??'').replace(/"/g,'""')+'"';
fs.writeFileSync(path.join(outDir,'ast_imports.csv'),cols.join(',')+'\n'+rows.map(r=>cols.map(c=>q(r[c])).join(',')).join('\n')+'\n');
console.log(JSON.stringify(summary,null,2));
