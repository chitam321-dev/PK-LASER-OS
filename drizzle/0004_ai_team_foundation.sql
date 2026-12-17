-- Additive PK LASER AI Team migration. Existing business tables are not altered.
CREATE TABLE IF NOT EXISTS ai_agent_tasks (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), requested_by uuid NOT NULL REFERENCES users(id),
 objective varchar(2000) NOT NULL, risk varchar(16) NOT NULL DEFAULT 'medium' CHECK(risk IN('low','medium','high','critical')),
 status varchar(16) NOT NULL DEFAULT 'queued' CHECK(status IN('queued','running','review','failed','cancelled')),
 input_context jsonb NOT NULL DEFAULT '{}'::jsonb, output jsonb, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_agent_tasks_requested_by_created_idx ON ai_agent_tasks(requested_by,created_at DESC);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_agent_tasks_status_created_idx ON ai_agent_tasks(status,created_at DESC);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_agent_runs (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), task_id uuid NOT NULL REFERENCES ai_agent_tasks(id) ON DELETE CASCADE,
 agent_id varchar(32) NOT NULL CHECK(agent_id IN('leader','sales','technical','marketing','operations','rnd')),
 model varchar(120) NOT NULL, status varchar(16) NOT NULL CHECK(status IN('running','completed','failed')),
 output_text text, error_code varchar(120), prompt_tokens integer, completion_tokens integer, total_tokens integer,
 started_at timestamptz NOT NULL DEFAULT now(), finished_at timestamptz
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_agent_runs_task_started_idx ON ai_agent_runs(task_id,started_at);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_approval_requests (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), task_id uuid NOT NULL REFERENCES ai_agent_tasks(id), requested_by uuid NOT NULL REFERENCES users(id),
 action_type varchar(40) NOT NULL CHECK(action_type IN('write_internal','send_external','mutate_shared_database','deploy_production')),
 payload jsonb NOT NULL, payload_hash varchar(64) NOT NULL, status varchar(16) NOT NULL DEFAULT 'pending' CHECK(status IN('pending','approved','rejected','expired')),
 reviewed_by uuid REFERENCES users(id), reviewed_at timestamptz, review_note varchar(1000),
 expires_at timestamptz NOT NULL DEFAULT(now()+interval '24 hours'), created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_approval_status_created_idx ON ai_approval_requests(status,created_at DESC);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_approval_events (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), approval_request_id uuid NOT NULL REFERENCES ai_approval_requests(id),
 actor_id uuid NOT NULL REFERENCES users(id), decision varchar(16) NOT NULL CHECK(decision IN('approved','rejected')),
 note varchar(1000) NOT NULL, created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_agent_memory (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), agent_id varchar(32) NOT NULL CHECK(agent_id IN('leader','sales','technical','marketing','operations','rnd')),
 memory_type varchar(24) NOT NULL CHECK(memory_type IN('working','episodic','knowledge')), content jsonb NOT NULL,
 source_ref varchar(500), verified_by uuid REFERENCES users(id), created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_agent_memory_lookup_idx ON ai_agent_memory(agent_id,memory_type,created_at DESC);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_agent_evaluations (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), run_id uuid NOT NULL REFERENCES ai_agent_runs(id) ON DELETE CASCADE,
 evaluator_id uuid REFERENCES users(id), score integer CHECK(score BETWEEN 1 AND 5), accepted boolean, feedback text, created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS ai_agent_event_ledger (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), task_id uuid REFERENCES ai_agent_tasks(id), actor_id uuid REFERENCES users(id),
 agent_id varchar(32), event_type varchar(80) NOT NULL, event_data jsonb NOT NULL DEFAULT '{}'::jsonb, created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS ai_agent_event_task_created_idx ON ai_agent_event_ledger(task_id,created_at);
