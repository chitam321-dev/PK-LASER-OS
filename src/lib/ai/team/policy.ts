import type {AgentAction,AgentRisk} from "../contracts";
export type TeamEnvironment="local"|"preview"|"production";
export function evaluateTeamAction(input:{action:AgentAction;risk:AgentRisk;environment:TeamEnvironment;approvalRecorded:boolean}){
 if(input.action==="deploy_production")return{allowed:false,requiresHumanApproval:true,reason:"Production deployment is disabled in AI Team; use the separate release process."};
 if(input.risk==="critical"&&input.action!=="read")return{allowed:false,requiresHumanApproval:true,reason:"Critical-risk tasks are read-only."};
 if(input.action==="mutate_shared_database"&&input.environment!=="local"&&!input.approvalRecorded)return{allowed:false,requiresHumanApproval:true,reason:"Shared database changes require recorded approval and rollback review."};
 if(["write_internal","send_external","mutate_shared_database"].includes(input.action)&&!input.approvalRecorded)return{allowed:false,requiresHumanApproval:true,reason:"Explicit human approval is required."};
 return{allowed:true,requiresHumanApproval:["write_internal","send_external","mutate_shared_database"].includes(input.action),reason:"Policy passed; downstream authorization and audit remain mandatory."};
}
