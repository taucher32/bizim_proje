import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.7';
import OpenAI from 'https://esm.sh/openai@4.28.0';

// Setup OpenAI client
const apiKey = Deno.env.get('OPENAI_API_KEY');
const openai = new OpenAI({
    apiKey: apiKey,
});

// Setup Supabase client
// WE USE SERVICE ROLE KEY TO BYPASS RLS FOR WRITES
const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
const supabaseServiceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';

const supabase = createClient(supabaseUrl, supabaseServiceRoleKey);

serve(async (req: Request) => {
    try {
        // 1. Parse the incoming request
        const { record } = await req.json();

        if (!apiKey) {
            throw new Error('OPENAI_API_KEY is not set. Please set it using "npx supabase secrets set"');
        }

        if (!record) {
            throw new Error('No record found in request body');
        }

        console.log('Generating story for record:', record);

        // 2. Call OpenAI API
        const completion = await openai.chat.completions.create({
            messages: [
                { role: 'system', content: 'You are a helpful assistant.' },
                {
                    role: 'user',
                    content: `Generate a short story based on this data: ${JSON.stringify(record)}`
                },
            ],
            model: 'gpt-4o',
        });

        const story = completion.choices[0].message.content;

        // 3. Save the result to Supabase
        if (story) {
            const { error } = await supabase
                .from('narratives')
                .insert({
                    story: story,
                    original_record: record
                });

            if (error) {
                console.error('Supabase write error:', error);
                throw error;
            }
        }

        // 4. Return success response
        return new Response(
            JSON.stringify({ status: 'success', story }),
            {
                headers: { 'Content-Type': 'application/json' },
                status: 200
            },
        );

    } catch (error: unknown) {
        console.error('Function error:', error);
        const message = error instanceof Error ? error.message : 'Unknown error';
        return new Response(
            JSON.stringify({ error: message }),
            {
                headers: { 'Content-Type': 'application/json' },
                status: 500
            },
        );
    }
});
