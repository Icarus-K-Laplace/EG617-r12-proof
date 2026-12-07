"use strict";
// Weakened triangle branch uses only one missing pair, whereas the
// no-triangle branch uses a matching of two whenever h >= 12.
const c2=n=>n*(n-1)/2;
const P=(a,n)=>{const q=Math.floor(n/a);return a*c2(q)+q*(n%a)};
const D=n=>c2(n)-11*P(12,n),max=Math.max;
function replay(triangleMatching){
 const bounds=Array.from({length:13},()=>[0,...Array(145).fill(null)]);
 const up=Array(13).fill(0),seed={"2,23":131,"3,35":210,"3,36":234,"4,47":284,"4,48":308};
 for(let a=1;a<=12;a++){
  for(let n=1;n<([0,12,24,37,49][a]??146);n++){
   let lo=Infinity;
   for(let h=0;h<n;h++){
    const m=n-1-h,E=bounds[a-1][m];if(E===null)continue;
    let s=max(c2(h+1)-D(h+1));
    if(h>=11){
     const b=max(0,m-up[a-2]);
     const k1=max(s,b-1);
     const k2=k1;
     const nt=max(k2,b-1,h>=12?2*(b-2):0);
     const g=a>=3?max(0,m-up[a-3]):Infinity;
     s=E+g<=D(m+3)?Math.min(nt,max(triangleMatching?k2:k1,g-3)):nt;
    }
    lo=Math.min(lo,max(Math.floor((n*h+1)/2),E+c2(h+1)+s));
   }
   lo=max(lo,seed[[a,n]]??0);if(lo<=D(n))bounds[a][n]=lo;
  }
  up[a]=bounds[a].findLastIndex(x=>x!==null);
 }
 const survivors=[];
 for(let d=0;d<12;d++)for(let j=0;j<12;j++){
  const a=11-j,n=144-d-12*j,cap=870-c2(d+1)-66*j,lo=bounds[a][n];
  if(lo!==null&&lo<=cap)survivors.push({a,n,d,j,cap,lo});
 }
 return {survivors,reg:bounds[11][132],up,bounds};
}

const keys=["2,23","3,35","3,36","4,47","4,48"];
const reference=replay(false);
const cases=[];
for(let mask=0;mask<32;mask++){
 const body=String(replay).replace(/seed=\{[^}]+\}/,"seed="+JSON.stringify(Object.fromEntries(keys.filter((_,i)=>mask&(1<<i)).map(k=>[k,({"2,23":131,"3,35":210,"3,36":234,"4,47":284,"4,48":308})[k]]))));
 const got=Function("c2","P","D","max","return ("+body+")(false)")(c2,P,D,max);
 cases.push({kept:keys.filter((_,i)=>mask&(1<<i)),survivors:got.survivors,regular:got.reg});
}
const solo=Function("c2","P","D","max","return ("+String(replay).replace(/seed=\{[^}]+\}/,'seed={"3,35":211}')+")(false)")(c2,P,D,max);
if(JSON.stringify(solo.survivors)!==JSON.stringify(reference.survivors)||solo.reg!==787)throw Error("single proved seed insufficient");
console.log(JSON.stringify({soloSeed:[3,35,211],survivors:solo.survivors,regular:solo.reg,maximumOrders:solo.up,cases},null,2));
