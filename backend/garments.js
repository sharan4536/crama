import catalogue from './garment-catalogue.json' with {type: 'json'};
import {ApiError, identifier, text, money} from './domain.js';
export const garmentDefaults = catalogue.garments;
export const garmentLabels = catalogue.measurementLabels;
const recipes = ['blouse', 'top', 'trousers', 'skirt', 'dress', 'drape', 'headwrap', 'jumpsuit', 'set', 'unsupported'];
const strings = (v, label, max = 40) => {
  if (!Array.isArray(v) || !v.length || v.length > max) throw new ApiError(400, `${label} is invalid.`);
  return [...new Set(v.map(s => text(s, label, {max: 100})))];
};
export function fabricOptionsInput(value) {
  if (value == null) return null;
  if (typeof value !== 'object' || Array.isArray(value)) throw new ApiError(400, 'Fabric settings are invalid.');
  const result = {};
  for (const [key, low, high] of [['mainWidth',45,300], ['liningWidth',45,300], ['netWidth',45,300], ['cancanWidth',45,300], ['fullness',0.25,3], ['netLayers',0,5], ['cancanTiers',0,5], ['tierHeight',10,100], ['gather',1,4], ['waste',0,50], ['shrinkage',0,30], ['repeat',0,100]]) {
    const v=value[key]; if (typeof v !== 'number' || !Number.isFinite(v) || v<low || v>high || (['netLayers','cancanTiers'].includes(key) && !Number.isInteger(v))) throw new ApiError(400, `Fabric ${key} is invalid.`); result[key]=v;
  }
  result.variant=text(value.variant,'Variant',{max:100});
  result.mainFabric=text(value.mainFabric,'Fabric',{max:60});
  if (!['None','Partial','Full'].includes(value.lining)) throw new ApiError(400,'Choose lining coverage.');
  result.lining=value.lining;
  if(!['Circle','Panelled','Gathered'].includes(value.shape ?? 'Circle')) throw new ApiError(400,'Choose skirt construction.');
  result.shape=value.shape ?? 'Circle';
  for(const key of ['interfacing','trim']) { if (typeof value[key] !== 'boolean') throw new ApiError(400,'Fabric option is invalid.'); result[key]=value[key]; }
  if(value.design != null) {
    if(typeof value.design !== 'object' || Array.isArray(value.design) || Object.keys(value.design).length>12) throw new ApiError(400,'Design selections are invalid.');
    result.design=Object.fromEntries(Object.entries(value.design).map(([k,v])=>[text(k,'Design attribute',{max:40}),text(v,'Design selection',{max:100})]));
  }
  if(value.componentMaterials != null) {
    if(typeof value.componentMaterials !== 'object' || Array.isArray(value.componentMaterials) || Object.keys(value.componentMaterials).length>10) throw new ApiError(400,'Component fabrics are invalid.');
    result.componentMaterials=Object.fromEntries(Object.entries(value.componentMaterials).map(([id,v])=>{
      identifier(id);
      if(!v || !Number.isFinite(v.mainWidth) || v.mainWidth<45 || v.mainWidth>300 || !['None','Partial','Full'].includes(v.lining)) throw new ApiError(400,'Check component fabric width and lining.');
      return [id,{mainFabric:text(v.mainFabric,'Component fabric',{max:60}),mainWidth:v.mainWidth,lining:v.lining}];
    }));
  }
  return result;
}
export function garmentInput(body) {
  if (!recipes.includes(body.recipe)) throw new ApiError(400,'Choose an estimation recipe.');
  const measurements = body.measurements?.length ? strings(body.measurements,'Measurements',100).map(identifier) : [];
  if (!measurements.length && body.recipe !== 'unsupported') throw new ApiError(400,'Add garment measurements.');
  const minimum={blouse:['chest','length','sleeveLength'],top:['chest','length','sleeveLength'],trousers:['waist','hips','length','inseam','thigh','ankle'],skirt:['waist','length'],dress:['chest','waist','topLength','bottomLength','sleeveLength'],jumpsuit:['chest','waist','hips','topLength','bottomLength','inseam'],drape:['drapeLength','drapeWidth'],headwrap:['head','drapeLength','drapeWidth']}[body.recipe] ?? [];
  if(minimum.some(k=>!measurements.includes(k))) throw new ApiError(400,`This recipe requires: ${minimum.join(', ')}.`);
  const labels={}; for(const key of measurements) labels[key]=text(body.labels?.[key] ?? garmentLabels[key] ?? key,'Measurement label',{max:100});
  const components=body.components?.length ? strings(body.components,'Components',10).map(identifier) : [];
  if (body.recipe==='set' && !components.length) throw new ApiError(400,'Choose set components.');
  return {name:text(body.name,'Garment name',{max:100}), category:text(body.category,'Category',{max:60}), description:text(body.description ?? '', 'Description',{required:false,max:500}), recipe:body.recipe, measurements, labels, variants:strings(body.variants,'Variants'), components, priceCents:money(body.priceCents ?? 0), archived:body.archived===true, workflow:strings(body.workflow,'Workflow',15)};
}
export async function handleGarments({request,response,workspace,path,body,db,role,changed,audit,uid}) {
  if(path[2]!=='garments') return false;
  if(role!=='owner') throw new ApiError(403,'Only the owner can change the garment master.');
  if(request.method!=='PUT' || path.length!==4) throw new ApiError(404,'Endpoint not found.');
  const id=identifier(path[3]), value=garmentInput(body), ref=workspace.collection('garments').doc(id);
  const result=await db.runTransaction(async tx=>{
    const studio=await tx.get(workspace), old=await tx.get(ref);
    if(value.recipe==='set') {
      const children=await Promise.all(value.components.map(c=>tx.get(workspace.collection('garments').doc(c))));
      value.components.forEach((c,i)=>{ const child=children[i].exists ? children[i].data() : garmentDefaults.find(v=>v.id===c); if(!child || child.recipe==='set' || c===id) throw new ApiError(400,'Sets require known individual components.'); });
    }
    const record={...value,currency:studio.data().currency ?? 'USD',_revision:(studio.data().collectionRevisions?.garments ?? 0)+1,updatedAt:new Date().toISOString()};
    if(old.exists && Object.entries(value).every(([k,v])=>JSON.stringify(old.data()[k])===JSON.stringify(v)) && old.data().currency===record.currency) return {id,...old.data()};
    tx.set(ref,record);changed(tx,workspace,'garments');audit(tx,workspace,uid,'garment.saved',id);return {id,...record};
  });response.json(result);return true;
}
