// Structural validation only. Does not inspect images, prove their hashes, authenticate human approvals, or certify aesthetics.
import {readFileSync} from "node:fs";
const gateChecks = {
  "A": [
    "landmarks",
    "proportion",
    "direction_weight",
    "contour_rhythm",
    "identity_silhouette",
    "native_comparison"
  ],
  "B": [
    "flat_masses",
    "value_separation",
    "identity",
    "native_comparison"
  ],
  "C": [
    "face_topology",
    "gaze_expression",
    "feature_ab",
    "native_comparison"
  ],
  "D": [
    "hair_mass",
    "contour_rhythm",
    "identity",
    "native_comparison"
  ],
  "E": [
    "lighting_clusters",
    "edge_noise",
    "identity_face_appeal",
    "native_comparison",
    "pixel_reproduction"
  ],
  "F": [
    "expression_readability",
    "on_model",
    "blink_or_role_equivalent"
  ],
  "G": [
    "key_pose_readability",
    "weight_contact_pivot",
    "on_model"
  ],
  "H": [
    "timing_spacing",
    "contact_pivot",
    "secondary_motion",
    "on_model",
    "pixel_reproduction"
  ],
  "I": [
    "layer_pivot_occlusion",
    "part_compatibility",
    "on_model"
  ],
  "J": [
    "runtime_authorization",
    "actual_game_readability",
    "filter_scale",
    "device_camera_background"
  ]
};
const readFiles = [
  "AGENTS.md",
  "docs/design-system/CHARACTER_DESIGN_GUIDELINES.md",
  "docs/design-system/NATIVE_PIXEL_CHARACTER_STANDARD.md",
  "docs/design-system/CHARACTER_PRODUCTION_FLOW.md",
  "docs/design-system/CHARACTER_PIXEL_QA_TEMPLATE.md",
  "docs/design-system/CHARACTER_VISUAL_REVIEW_PROTOCOL.md",
  "docs/design-system/PIXEL_RESEARCH_SOURCES.md",
  "docs/design-system/DS-05.md",
  "docs/design-system/DS-07.md",
  "docs/design-system/PIXEL_BY_CODE.md",
  "docs/design-system/VISUAL_ARCHIVE_POLICY.md",
  "docs/development/SESSION_RESUME.md"
];
function validate(r,phase="review"){
 const errors=[];const nonempty=x=>typeof x==="string"&&x.trim().length>0;
 const hash=x=>typeof x==="string"&&/^[0-9a-f]{64}$/i.test(x);
 const approved=a=>a?.status==="ACCEPTED"&&nonempty(a.reference)&&nonempty(a.quote)&&hash(a.artifact_sha256);
 if(!["preflight","archive","review","advance"].includes(phase))return ["unknown phase"];
 if(!r||typeof r!=="object")return ["record required"];
 const gates=Object.keys(gateChecks),g=r.gate;
 if(!gates.includes(g))return ["invalid gate"];
 for(const k of ["task_id","target","intent","latest_feedback","target_record","method","change_hypothesis"])if(!nonempty(r[k]))errors.push("missing "+k);
 if(!/^[0-9a-f]{40}$/i.test(r.revision??""))errors.push("revision must be Git SHA");
 for(const file of readFiles)if(!Array.isArray(r.read_files)||!r.read_files.includes(file))errors.push("required read missing: "+file);
 if(!nonempty(r.approved_reference?.locator)||!hash(r.approved_reference?.sha256))errors.push("approved reference locator and SHA256 required");
 if(!Array.isArray(r.rules)||!r.rules.length||!r.rules.every(x=>/^[MSO]\d{2}$/.test(x)))errors.push("applicable research rule IDs required");
 const idx=gates.indexOf(g);
 for(const earlier of gates.slice(0,idx))if(!approved(r.prior_approvals?.[earlier]))errors.push("missing prior user approval: "+earlier);
 if(g==="J"&&!nonempty(r.dev_authorization))errors.push("Gate J requires separate DEV authorization reference");
 if(phase==="preflight")return errors;
 if(!hash(r.artifact_sha256))errors.push("candidate SHA256 required");
 const evidence=r.evidence??{};
 for(const k of gateChecks[g]){
  const v=r.checks?.[k];
  if(!v||!["PASS","FAIL","NOT_RUN"].includes(v.status)||!nonempty(v.observation))errors.push("check missing or invalid: "+k);
  else {
   if(!Array.isArray(v.evidence)||!v.evidence.length||v.evidence.some(id=>!nonempty(evidence[id]?.locator)||!hash(evidence[id]?.sha256)))errors.push("evidence missing: "+k);
   if(["review","advance"].includes(phase)&&v.status!=="PASS")errors.push("visual check not passed: "+k);
  }
 }
 if(!nonempty(r.reviewer)||!nonempty(r.review_summary))errors.push("visual reviewer and actual observation required");
 if(!["SELF","INDEPENDENT"].includes(r.review_mode))errors.push("review mode required");
 if(!nonempty(r.technical_status)||!["PASS","FAIL","NOT_RUN"].includes(r.technical_status))errors.push("technical status required");
 if(["review","advance"].includes(phase)&&r.technical_status==="FAIL")errors.push("technical failure blocks submission");
 if(!["PENDING","REJECTED","ACCEPTED"].includes(r.user_approval?.status))errors.push("user approval status required");
 if(r.user_approval?.status==="ACCEPTED"&&(!approved(r.user_approval)||r.user_approval.artifact_sha256!==r.artifact_sha256))errors.push("acceptance must reference exact artifact and user quote");
 if(["review","advance"].includes(phase)&&r.user_approval?.status==="REJECTED")errors.push("rejected artifact cannot advance or be resubmitted");
 if(phase==="advance"&&!approved(r.user_approval))errors.push("explicit user approval required to advance");
 return errors;
}
const [file,phase="review"]=process.argv.slice(2);
if(!file){console.error("usage: node validate-review.mjs RECORD.json [preflight|archive|review|advance]");process.exit(2)}
try{const errors=validate(JSON.parse(readFileSync(file,"utf8")),phase);if(errors.length){console.error(errors.join("\n"));process.exitCode=1}else{console.log("STRUCTURE_PASS — not an aesthetic or authenticity verdict")}}catch(e){console.error(e.message);process.exitCode=2}
