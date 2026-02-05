-- Enable the pg_net extension if not already enabled
create extension if not exists "pg_net";

-- Create the trigger function that calls the Edge Function
create or replace function public.handle_new_log()
returns trigger as $$
declare
  -- REPLACE 'https://<PROJECT_REF>.supabase.co/functions/v1/generate-story' with your actual Function URL
  -- You can find this in the Supabase Dashboard -> Edge Functions
  function_url text := 'https://<PROJECT_REF>.supabase.co/functions/v1/generate-story';
begin
  perform
    net.http_post(
      url := function_url,
      headers := jsonb_build_object(
        'Content-Type', 'application/json'
      ),
      body := jsonb_build_object('record', new)
    );
  return new;
end;
$$ language plpgsql;

-- Create the trigger on the 'logs' table
drop trigger if exists on_log_created on public.logs;

create trigger on_log_created
after insert on public.logs
for each row execute function public.handle_new_log();
