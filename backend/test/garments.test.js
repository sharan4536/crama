import {test} from 'node:test';
import assert from 'node:assert/strict';
import {garments, orderInput, measurementsInput} from '../domain.js';
import {garmentDefaults, garmentInput, fabricOptionsInput} from '../garments.js';
const options={variant:'Straight',mainFabric:'Cotton',mainWidth:152.4,lining:'None',liningWidth:140,netWidth:150,cancanWidth:90,fullness:1,netLayers:0,cancanTiers:0,tierHeight:30,gather:2,waste:10,shrinkage:5,repeat:0,interfacing:false,trim:false,shape:'Circle',design:{Fit:'Regular'}};
test('all garment master templates accept their distinct measurements and sets',()=>{
 assert.equal(garmentDefaults.length,63);
 for(const g of garmentDefaults){
  const m=Object.fromEntries(g.measurements.map(k=>[k,20]));
  const order=orderInput({id:'test',customerId:'customer',garmentId:g.id,measurements:m,priceCents:100,depositCents:0,dueDate:'2030-01-01'});
  assert.equal(order.itemName,g.name);
  if(g.measurements.length) assert.throws(()=>orderInput({id:'test',customerId:'customer',garmentId:g.id,measurements:{},priceCents:100,depositCents:0,dueDate:'2030-01-01'}));
 }
 assert.equal(garments.length,69);
});
test('custom garment recipe requirements, zero sleeves and malformed settings are validated',()=>{
 const blouse=garmentDefaults.find(g=>g.id==='W01');
 assert.equal(garmentInput({...blouse,workflow:['Cut','Stitch']}).name,'Blouse');
 assert.throws(()=>garmentInput({...blouse,measurements:['waist'],workflow:['Cut']}),/requires/);
 assert.equal(measurementsInput({sleeveLength:0,frontNeck:0,W01_backNeck:0}).sleeveLength,0);
 assert.throws(()=>measurementsInput({waist:0}));
 assert.throws(()=>measurementsInput(JSON.parse('{"__proto__":23}')));
 assert.equal(fabricOptionsInput(options).mainWidth,152.4);
 assert.equal(fabricOptionsInput(options).design.Fit,'Regular');
 assert.throws(()=>fabricOptionsInput({...options,shrinkage:100}));
 assert.throws(()=>fabricOptionsInput({...options,netLayers:1.5}));
 assert.throws(()=>fabricOptionsInput({...options,mainWidth:0}));
 assert.equal(fabricOptionsInput({...options,componentMaterials:{W17:{mainFabric:'Georgette',mainWidth:111.76,lining:'None'}}}).componentMaterials.W17.mainFabric,'Georgette');
 assert.throws(()=>fabricOptionsInput({...options,componentMaterials:{W17:{mainFabric:'Net',mainWidth:0,lining:'None'}}}));
});
