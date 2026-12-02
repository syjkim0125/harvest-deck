// Browser cadence, not Godot FPS. Software WebGL CI is not a real mobile device.
export async function sampleCadence(page, duration=600) {
  return page.evaluate(ms=>new Promise(resolve=>{
    const intervals=[]; let last=null, first=null, handle=0, finished=false;
    const finish=()=>{if(finished)return;finished=true;cancelAnimationFrame(handle);
      intervals.sort((a,b)=>a-b);
      const p=q=>intervals.length?intervals[Math.ceil(intervals.length*q)-1]:null;
      resolve({samples:intervals.length,p50_ms:p(.5),p95_ms:p(.95),max_ms:intervals.at(-1)??null});
    };
    const timer=setTimeout(finish,ms+1500);
    function tick(t){if(finished)return;if(first===null)first=t;
      if(last!==null)intervals.push(t-last);last=t;
      if(t-first>=ms){clearTimeout(timer);finish();}else handle=requestAnimationFrame(t);
    }
    handle=requestAnimationFrame(tick);
  }),duration);
}
export async function resourceSnapshot(page){
  return page.evaluate(()=>performance.getEntriesByType('resource').filter(r=>new URL(r.name).origin===location.origin)
    .map(r=>({url:new URL(r.name).pathname,transfer:r.transferSize,encoded:r.encodedBodySize,decoded:r.decodedBodySize,duration_ms:r.duration,end_ms:r.responseEnd})));
}
