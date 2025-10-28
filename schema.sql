
\restrict lKcBSQjpSgxO56orq5QcdedZbWrAget05a5CzeXXKQQDNcD4qK3tsvMAMdc5CRN


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_graphql" WITH SCHEMA "graphql";






CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgjwt" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."log_equipment_changes"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    INSERT INTO public.equipment_audit_log (equipment_id, action, user_id, details)
    VALUES (
        CASE WHEN TG_OP = 'DELETE' THEN OLD.id ELSE NEW.id END,
        TG_OP,
        auth.uid(),
        CASE 
            WHEN TG_OP = 'INSERT' THEN jsonb_build_object('new', row_to_json(NEW))
            WHEN TG_OP = 'UPDATE' THEN jsonb_build_object('old', row_to_json(OLD), 'new', row_to_json(NEW))
            WHEN TG_OP = 'DELETE' THEN jsonb_build_object('old', row_to_json(OLD))
            ELSE NULL
        END
    );
    RETURN NULL;
END;
$$;


ALTER FUNCTION "public"."log_equipment_changes"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_equipment_type"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$BEGIN
  -- Set equipment_type based on configuration_type
  CASE NEW.configuration_type
    WHEN 'mclimate.vicki' THEN
      NEW.equipment_type := 'thermostat';
    ELSE
      NEW.equipment_type := 'sensor'; -- Default to sensor if unknown
  END CASE;
  
  RETURN NEW;
END;$$;


ALTER FUNCTION "public"."set_equipment_type"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."update_updated_at"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."devices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "device_id" "text" NOT NULL,
    "semaphore" boolean DEFAULT false NOT NULL,
    "semaphore_lock_time" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "semaphore_locked_by" "text"
);


ALTER TABLE "public"."devices" OWNER TO "postgres";


COMMENT ON COLUMN "public"."devices"."semaphore_locked_by" IS 'Identifier for the process that currently holds the semaphore lock';



CREATE TABLE IF NOT EXISTS "public"."equipment" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "dev_eui" "text" NOT NULL,
    "app_eui" "text" NOT NULL,
    "app_key" "text" NOT NULL,
    "serial_number" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "configuration_type" "text" NOT NULL,
    "equipment_type" "text",
    CONSTRAINT "equipment_configuration_type_check" CHECK (("configuration_type" = ANY (ARRAY['dragino.lht52'::"text", 'mclimate.co2_display'::"text", 'mclimate.vicki'::"text", 'mclimate.wireless_thermostat'::"text", 'milesight.ws203'::"text", 'elsys.ers_co2'::"text"])))
);


ALTER TABLE "public"."equipment" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."equipment_audit_log" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "equipment_id" "uuid",
    "action" "text" NOT NULL,
    "user_id" "uuid",
    "details" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."equipment_audit_log" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."scandit_license_usage" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "timestamp" timestamp with time zone DEFAULT "now"() NOT NULL,
    "ip_address" "text",
    "user_agent" "text"
);


ALTER TABLE "public"."scandit_license_usage" OWNER TO "postgres";


ALTER TABLE ONLY "public"."devices"
    ADD CONSTRAINT "devices_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."equipment_audit_log"
    ADD CONSTRAINT "equipment_audit_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."equipment"
    ADD CONSTRAINT "equipment_dev_eui_key" UNIQUE ("dev_eui");



ALTER TABLE ONLY "public"."equipment"
    ADD CONSTRAINT "equipment_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."equipment"
    ADD CONSTRAINT "equipment_serial_number_key" UNIQUE ("serial_number");



ALTER TABLE ONLY "public"."scandit_license_usage"
    ADD CONSTRAINT "scandit_license_usage_pkey" PRIMARY KEY ("id");



CREATE INDEX "idx_equipment_dev_eui" ON "public"."equipment" USING "btree" ("dev_eui");



CREATE INDEX "idx_equipment_serial_number" ON "public"."equipment" USING "btree" ("serial_number");



CREATE OR REPLACE TRIGGER "equipment_audit_delete" AFTER DELETE ON "public"."equipment" FOR EACH ROW EXECUTE FUNCTION "public"."log_equipment_changes"();

ALTER TABLE "public"."equipment" DISABLE TRIGGER "equipment_audit_delete";



CREATE OR REPLACE TRIGGER "equipment_audit_insert" AFTER INSERT ON "public"."equipment" FOR EACH ROW EXECUTE FUNCTION "public"."log_equipment_changes"();



CREATE OR REPLACE TRIGGER "equipment_audit_update" AFTER UPDATE ON "public"."equipment" FOR EACH ROW EXECUTE FUNCTION "public"."log_equipment_changes"();



CREATE OR REPLACE TRIGGER "equipment_updated_at" BEFORE UPDATE ON "public"."equipment" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at"();



CREATE OR REPLACE TRIGGER "set_equipment_type_trigger" BEFORE INSERT OR UPDATE ON "public"."equipment" FOR EACH ROW EXECUTE FUNCTION "public"."set_equipment_type"();



CREATE OR REPLACE TRIGGER "set_timestamp" BEFORE UPDATE ON "public"."devices" FOR EACH ROW EXECUTE FUNCTION "public"."update_updated_at"();



ALTER TABLE ONLY "public"."equipment_audit_log"
    ADD CONSTRAINT "equipment_audit_log_equipment_id_fkey" FOREIGN KEY ("equipment_id") REFERENCES "public"."equipment"("id");



ALTER TABLE ONLY "public"."scandit_license_usage"
    ADD CONSTRAINT "scandit_license_usage_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id");



CREATE POLICY "Allow all operations for admin users" ON "public"."equipment" USING ((("auth"."jwt"() ->> 'email'::"text") = 'admin@example.com'::"text"));



CREATE POLICY "Allow authenticated users to insert usage logs" ON "public"."scandit_license_usage" FOR INSERT TO "authenticated" WITH CHECK (("auth"."uid"() = "user_id"));



CREATE POLICY "Allow authenticated users to modify devices" ON "public"."devices" FOR UPDATE USING (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "Allow authenticated users to view devices" ON "public"."devices" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "Allow read for authenticated users" ON "public"."equipment" FOR SELECT USING (("auth"."role"() = 'authenticated'::"text"));



CREATE POLICY "Allow users to view their own logs" ON "public"."scandit_license_usage" FOR SELECT TO "authenticated" USING (("auth"."uid"() = "user_id"));



ALTER TABLE "public"."devices" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."equipment" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."equipment_audit_log" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."scandit_license_usage" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";











































































































































































GRANT ALL ON FUNCTION "public"."log_equipment_changes"() TO "anon";
GRANT ALL ON FUNCTION "public"."log_equipment_changes"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."log_equipment_changes"() TO "service_role";



GRANT ALL ON FUNCTION "public"."set_equipment_type"() TO "anon";
GRANT ALL ON FUNCTION "public"."set_equipment_type"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_equipment_type"() TO "service_role";



GRANT ALL ON FUNCTION "public"."update_updated_at"() TO "anon";
GRANT ALL ON FUNCTION "public"."update_updated_at"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_updated_at"() TO "service_role";


















GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."devices" TO "anon";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."devices" TO "authenticated";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."devices" TO "service_role";



GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment" TO "anon";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment" TO "authenticated";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment" TO "service_role";



GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment_audit_log" TO "anon";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment_audit_log" TO "authenticated";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."equipment_audit_log" TO "service_role";



GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."scandit_license_usage" TO "anon";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."scandit_license_usage" TO "authenticated";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLE "public"."scandit_license_usage" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLES TO "service_role";






























\unrestrict lKcBSQjpSgxO56orq5QcdedZbWrAget05a5CzeXXKQQDNcD4qK3tsvMAMdc5CRN

RESET ALL;
