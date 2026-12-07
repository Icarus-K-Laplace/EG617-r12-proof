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
    let s=max(P(10,h),c2(h+1)-D(h+1),c2(h)-D(h));
    if(h>=11){
     const b=max(0,m-up[a-2]);if(E+b>D(m+2))continue;
     const k1=max(s,b-1,b-c2(2)+P(a,2));
     const k2=h>=12?max(k1,2*b-c2(4)+P(a,4)):k1;
     const nt=max(k2,b-1,h>=12?2*(b-2):0);
     const g=a>=3?max(0,m-up[a-3]):Infinity;
     s=E+g<=D(m+3)?Math.min(nt,max(triangleMatching?k2:k1,g-3)):nt;
    }
    lo=Math.min(lo,max(Math.floor((n*h+1)/2),E+c2(h+1)+s));
   }
   lo=max(lo,P(a,n),seed[[a,n]]??0);if(lo<=D(n))bounds[a][n]=lo;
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
const baseline=replay(true),branch=replay(false);
const changes=branch.bounds.flatMap((row,a)=>row.flatMap((lo,n)=>lo===baseline.bounds[a][n]?[]:[[a,n,baseline.bounds[a][n],lo]]));
if(JSON.stringify(branch.survivors)!=='[{"a":5,"n":61,"d":11,"j":6,"cap":408,"lo":397}]'||branch.reg!==790)throw Error("closure endpoints changed");
console.log(JSON.stringify({survivors:branch.survivors,regular132Lower:branch.reg,maximumOrders:branch.up,changesCount:changes.length,changes:changes.slice(0,25)},null,2));
