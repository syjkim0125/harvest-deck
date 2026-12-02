// Browser cadence, not Godot FPS. Use an isolated Chromium world so the
// measurement never calls or replaces the engine's main-world RAF wrapper.
export async function sampleCadence(page, duration=600) {
  const ms=Math.max(100,Math.min(1500,Number(duration)||600));
  let session;
  try {
    session=await page.context().newCDPSession(page);
    const {frameTree}=await session.send('Page.getFrameTree');
    const {executionContextId}=await session.send('Page.createIsolatedWorld',{frameId:frameTree.frame.id,worldName:'void-perf-qa'});
    const expression=`new Promise(resolve=>{
      const intervals=[];let last=null,first=null,finished=false,handle=0;
      const raf=window.requestAnimationFrame.bind(window);
      const caf=window.cancelAnimationFrame.bind(window);
      const finish=()=>{if(finished)return;finished=true;clearTimeout(timer);if(handle)caf(handle);
        intervals.sort((a,b)=>a-b);
        const p=q=>intervals.length?intervals[Math.ceil(intervals.length*q)-1]:null;
        resolve({samples:intervals.length,p50_ms:p(.5),p95_ms:p(.95),max_ms:intervals.at(-1)??null});};
      const timer=setTimeout(finish,${ms}+1500);
      const tick=t=>{if(finished)return;if(first===null)first=t;if(last!==null)intervals.push(t-last);last=t;
        if(t-first>=${ms})finish();else handle=raf(tick);};
      handle=raf(tick);
    })`;
    const result=await session.send('Runtime.evaluate',{expression,contextId:executionContextId,awaitPromise:true,returnByValue:true});
    if(result.exceptionDetails||!result.result.value)throw Error('isolated RAF sample unavailable');
    return result.result.value;
  }catch(e){
    // Telemetry is advisory. Real page errors remain independently gated.
    return {samples:0,p50_ms:null,p95_ms:null,max_ms:null,error:String(e)};
  }finally{
    if(session)await session.detach().catch(()=>{});
  }
}
export async function resourceSnapshot(page){
  return page.evaluate(()=>performance.getEntriesByType('resource').filter(r=>new URL(r.name).origin===location.origin)
    .map(r=>({url:new URL(r.name).pathname,transfer:r.transferSize,encoded:r.encodedBodySize,decoded:r.decodedBodySize,duration_ms:r.duration,end_ms:r.responseEnd})));
}
