import {NextRequest,NextResponse} from "next/server";
import {z} from "zod";
import {readSession} from "@/lib/session";
import {createTeamTask,listTeamTasks} from "@/lib/ai/team/store";
export const runtime="nodejs",dynamic="force-dynamic";
const schema=z.object({objective:z.string().trim().min(5).max(2000),risk:z.enum(["low","medium","high","critical"]).default("medium"),context:z.record(z.string(),z.unknown()).default({})});
export async function GET(){const s=await readSession();if(!s)return NextResponse.json({error:"Unauthorized"},{status:401});try{return NextResponse.json({tasks:await listTeamTasks(s.userId,s.role==="admin")},{headers:{"Cache-Control":"no-store"}});}catch{return NextResponse.json({error:"AI_TEAM_DATABASE_UNAVAILABLE"},{status:503});}}
export async function POST(req:NextRequest){const s=await readSession();if(!s)return NextResponse.json({error:"Unauthorized"},{status:401});const n=Number(req.headers.get("content-length")??"0");if(Number.isFinite(n)&&n>24000)return NextResponse.json({error:"Payload too large"},{status:413});let raw:unknown;try{raw=await req.json();}catch{return NextResponse.json({error:"Invalid JSON"},{status:400});}const p=schema.safeParse(raw);if(!p.success)return NextResponse.json({error:p.error.issues[0]?.message??"Invalid task"},{status:400});try{const task=await createTeamTask({...p.data,requestedBy:s.userId});return NextResponse.json({task,next:"POST /api/ai/team/runs with taskId"},{status:201});}catch{return NextResponse.json({error:"AI_TEAM_DATABASE_UNAVAILABLE"},{status:503});}}
