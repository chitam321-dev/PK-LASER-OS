import {runAgent,type AgentRuntimeResult} from "./runtime";
import type {SpecialistAgentId} from "./registry";
const ROUTES:Array<{agent:SpecialistAgentId;terms:string[]}=[
{agent:"technical",terms:["laser","máy","servo","plc","driver","raytools","boci","cypcut","lỗi","bảo trì","kỹ thuật","chẩn đoán"]},
{agent:"sales",terms:["khách","bán","doanh thu","báo giá","lead","đơn hàng","kinh doanh","phụ kiện"]},
{agent:"marketing",terms:["seo","facebook","zalo","tiktok","nội dung","quảng cáo","marketing","video"]},
{agent:"operations",terms:["kho","tồn","công nợ","chi phí","kpi","nhân sự","tiến độ","vận hành"]},
{agent:"rnd",terms:["thiết kế","cad","dxf","bom","mô phỏng","nghiên cứu","chế tạo","động lực học","r&d"]}];
export function selectSpecialists(objective:string):SpecialistAgentId[]{const s=objective.toLocaleLowerCase("vi");const a=ROUTES.filter(r=>r.terms.some(t=>s.includes(t))).map(r=>r.agent);return a.length?[...new Set(a)].slice(0,3):["sales"];}
export async function orchestrateTask(input:{objective:string;context:Record<string,unknown>}){
 const specialists:AgentRuntimeResult[]=await Promise.all(selectSpecialists(input.objective).map(agentId=>runAgent({agentId,objective:input.objective,context:input.context})));
 const leader=await runAgent({agentId:"leader",objective:"Điều phối và tổng hợp: "+input.objective,context:input.context,priorResults:specialists.map(({agentId,output})=>({agentId,output}))});
 return{specialists,leader};
}
