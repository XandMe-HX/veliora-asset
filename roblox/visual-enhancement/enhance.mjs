// XandMe Visual Suite v2.7 — offline enhancement companion.
// Node.js 18+, FFmpeg on PATH; optional official Real-ESRGAN ncnn-vulkan.
import {spawnSync} from "node:child_process";
import {existsSync,statSync,mkdtempSync,mkdirSync,rmSync,copyFileSync,constants,realpathSync,readdirSync} from "node:fs";
import {resolve,dirname,join} from "node:path";
import {pathToFileURL} from "node:url";
import {tmpdir} from "node:os";
export function parseArgs(args){
 const [kind,input,output,...rest]=args;
 if(!["image","video"].includes(kind)||!input||!output)throw Error("Usage: image|video INPUT OUTPUT [options]");
 if(input===output)throw Error("Input and output must be different");
 const o={kind,input,output,scale:2,preset:"natural",ai:null,model:"general",seconds:null,fps:null,sourceFPS:30,crf:17,ffmpeg:"ffmpeg"};
 const options={"--scale":"scale","--preset":"preset","--ai":"ai","--model":"model","--seconds":"seconds","--fps":"fps","--source-fps":"sourceFPS","--crf":"crf","--ffmpeg":"ffmpeg"};
 for(let i=0;i<rest.length;i+=2){const k=options[rest[i]],v=rest[i+1];if(!k||!v||v.startsWith("--"))throw Error("Invalid option: "+rest[i]);o[k]=["scale","seconds","fps","sourceFPS","crf"].includes(k)?Number(v):v}
 if(![1,2,3,4].includes(o.scale))throw Error("Scale must be 1, 2, 3 or 4");
 if(!["natural","clean","detail"].includes(o.preset))throw Error("Unknown preset");
 if(!["general","anime"].includes(o.model))throw Error("Unknown model");
 if(o.seconds!==null&&(!Number.isFinite(o.seconds)||o.seconds<=0||o.seconds>3600))throw Error("Invalid seconds");
 if(o.fps!==null&&(!Number.isInteger(o.fps)||o.fps<24||o.fps>120))throw Error("FPS must be 24–120");
 if(!Number.isInteger(o.sourceFPS)||o.sourceFPS<24||o.sourceFPS>60)throw Error("Source FPS must be 24–60");
 if(!Number.isInteger(o.crf)||o.crf<12||o.crf>28)throw Error("CRF must be 12–28");
 if(kind==="image"&&(o.fps!==null||o.seconds!==null))throw Error("Video-only option");
 if(kind==="video"&&o.ai&&(o.seconds===null||o.seconds>15))throw Error("AI video requires --seconds 1–15 for bounded preview");
 if(kind==="video"&&o.ai&&o.seconds<1)throw Error("AI preview must be at least 1 second");
 if(o.ai&&o.scale===1)throw Error("AI scale must be 2–4");
 if(kind==="image"&&!/\.png$/i.test(output))throw Error("Image output must be PNG");
 if(kind==="video"&&!/\.mp4$/i.test(output))throw Error("Video output must be MP4");
 return o
}
export function buildFilters(o,{aiInput=false,video=false}={}){
 const presets={natural:["hqdn3d=1.0:0.8:2.0:1.5","eq=contrast=1.02:saturation=1.015","unsharp=5:5:0.30:5:5:0"],clean:["hqdn3d=2.0:1.5:3.0:2.0","unsharp=5:5:0.22:5:5:0"],detail:["hqdn3d=0.7:0.5:1.2:1.0","unsharp=5:5:0.55:5:5:0"]};
 const f=[...presets[o.preset]];
 if(video&&o.fps!==null)f.unshift("minterpolate=fps="+o.fps+":mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1:scd=fdiff");
 if(!aiInput&&o.scale!==1)f.push("scale=iw*"+o.scale+":ih*"+o.scale+":flags=lanczos");
 if(aiInput&&o.model==="general"&&o.scale!==4)f.push("scale=iw*"+o.scale+"/4:ih*"+o.scale+"/4:flags=lanczos");
 if(video)f.push("scale=trunc(iw/2)*2:trunc(ih/2)*2");
 return f.join(",")
}
function run(exe,args,cwd){
 console.log("[RUN]",exe,args.join(" "));
 const p=spawnSync(exe,args,{cwd,stdio:"inherit",shell:false,windowsHide:true});
 if(p.error)throw p.error;
 if(p.status!==0)throw Error("Process failed: "+exe+" ("+p.status+")");
}
function main(){
 const args=process.argv.slice(2);
 if(!args.length||args.includes("--help")){
  console.log("node enhance.mjs image|video INPUT OUTPUT [--scale 1|2|3|4] [--preset natural|clean|detail] [--ai PATH_TO_REALESRGAN] [--model general|anime] [--fps 24..120] [--seconds N] [--source-fps 24..60] [--crf 12..28] [--ffmpeg PATH]");
  return;
 }
 const o=parseArgs(args);
 o.input=realpathSync(resolve(o.input));o.output=resolve(o.output);
 if(!statSync(o.input).isFile())throw Error("Input must be a file");
 if(existsSync(o.output))throw Error("Output already exists; choose a new name");
 if(!existsSync(dirname(o.output)))throw Error("Output folder does not exist");
 if(o.ai){o.ai=realpathSync(resolve(o.ai));if(!statSync(o.ai).isFile())throw Error("AI binary must be a file")}
 const ff=o.ffmpeg==="ffmpeg"?o.ffmpeg:resolve(o.ffmpeg);
 const temp=mkdtempSync(join(tmpdir(),"xwm-enhance-"));
 try{
  const result=join(temp,o.kind==="image"?"result.png":"result.mp4");
  const ai=(input,output)=>{
   const model=o.model==="general"?"realesrgan-x4plus":"realesr-animevideov3";
   const scale=o.model==="general"?4:o.scale;
   run(o.ai,["-i",input,"-o",output,"-n",model,"-s",String(scale),"-t","128","-f","png"],dirname(o.ai));
  };
  if(o.kind==="image"){
   let input=o.input;
   if(o.ai){
    const png=join(temp,"source.png"),enhanced=join(temp,"ai.png");
    run(ff,["-hide_banner","-nostdin","-n","-i",input,"-frames:v","1","-update","1",png]);
    ai(png,enhanced);input=enhanced;
   }
   run(ff,["-hide_banner","-nostdin","-n","-i",input,"-vf",buildFilters(o,{aiInput:!!o.ai}),"-frames:v","1","-update","1",result]);
  }else{
   let inputArgs=["-i",o.input],audioMap="0:a:0?";
   if(o.ai){
    const frames=join(temp,"frames"),enhanced=join(temp,"enhanced");
    mkdirSync(frames);mkdirSync(enhanced);
    run(ff,["-hide_banner","-nostdin","-n","-i",o.input,"-t",String(o.seconds),"-vf","fps="+o.sourceFPS,"-start_number","1",join(frames,"%08d.png")]);
    ai(frames,enhanced);
    const expected=readdirSync(frames).filter(x=>/^[0-9]{8}\.png$/.test(x)).sort();
    const actual=readdirSync(enhanced).filter(x=>/^[0-9]{8}\.png$/.test(x)).sort();
    if(!expected.length||expected.join("|")!==actual.join("|"))throw Error("AI frame sequence incomplete or renamed");
    inputArgs=["-framerate",String(o.sourceFPS),"-start_number","1","-i",join(enhanced,"%08d.png"),"-i",o.input];
    audioMap="1:a:0?";
   }
   const duration=o.seconds===null?[]:["-t",String(o.seconds)];
   run(ff,["-hide_banner","-nostdin","-n",...inputArgs,...duration,"-map","0:v:0","-map",audioMap,
    "-vf",buildFilters(o,{aiInput:!!o.ai,video:true}),"-c:v","libx264","-preset","medium","-crf",String(o.crf),
    "-pix_fmt","yuv420p","-c:a","aac","-b:a","192k","-af","apad","-movflags","+faststart","-shortest",result]);
  }
  if(!existsSync(result)||statSync(result).size===0)throw Error("No output produced");
  copyFileSync(result,o.output,constants.COPYFILE_EXCL);
  console.log("Saved:",o.output);
 }finally{rmSync(temp,{recursive:true,force:true})}
}
if(process.argv[1]&&import.meta.url===pathToFileURL(resolve(process.argv[1])).href){
 try{main()}catch(e){console.error("[ERROR]",e.message);process.exitCode=1}
}
