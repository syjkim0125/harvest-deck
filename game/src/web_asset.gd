extends RefCounted
## Web transport: use the browser's fetch, then poll the returned JS object.
## Avoid depending on an HTTPRequest completion signal in the WASM main loop.
static func request(relative: String, kind: String, timeout: float) -> JavaScriptObject:
	if not OS.has_feature("web"):
		return null
	var script := """(function(relative,kind,seconds){
		const state={status:'pending',error:'',data:null,width:0,height:0};
		const controller=new AbortController();
		state.cancel=()=>{controller.abort();state.status='cancelled';state.data=null;};
		const timer=setTimeout(()=>controller.abort(),seconds*1000);
		fetch(new URL(relative,window.location.href),{signal:controller.signal})
		.then(r=>{if(!r.ok)throw Error('HTTP '+r.status);return kind==='text'?r.text():r.blob();})
		.then(async data=>{
			if(state.status!=='pending')return;
			if(kind==='text'){state.data=data;state.status='ready';return;}
			const bitmap=await createImageBitmap(data);
			try {
				if(state.status!=='pending')return;
				if(bitmap.width<=0||bitmap.height<=0||bitmap.width*bitmap.height>16777216)throw Error('image dimensions');
				const canvas=document.createElement('canvas');
				canvas.width=bitmap.width;canvas.height=bitmap.height;
				const ctx=canvas.getContext('2d',{willReadFrequently:true});
				ctx.drawImage(bitmap,0,0);
				state.width=bitmap.width;state.height=bitmap.height;
				state.data=new Uint8Array(ctx.getImageData(0,0,canvas.width,canvas.height).data.buffer);
				state.status='ready';
			} finally {bitmap.close();}
		}).catch(e=>{if(state.status==='pending'){state.error=String(e);state.status='error';}})
		.finally(()=>clearTimeout(timer));
		return state;
	})(%s,%s,%s)""" % [JSON.stringify(relative),JSON.stringify(kind),str(timeout)]
	return JavaScriptBridge.eval(script,true)

static func take_image(job: JavaScriptObject) -> Image:
	if job == null or str(job.status) != "ready":
		return null
	var w := int(job.width)
	var h := int(job.height)
	if w<=0 or h<=0 or w*h>16777216:
		return null
	var bytes := JavaScriptBridge.js_buffer_to_packed_byte_array(job.data)
	job.data = null
	if bytes.size() != w*h*4:
		return null
	return Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)
