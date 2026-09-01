
CREATE TABLE "crmdm"."ads_mkt_act_tsk_mon_zb" (
	"data_date" character varying(8 char) NOT NULL,
	"stat_obj" character varying(20 char) NOT NULL,
	"mkt_act_id" character varying(40 char) NOT NULL,
	"indx_code" character varying(20 char) NULL,
	"base_val" numeric(20,2) NULL,
	"curnt_val" numeric(20,2) NULL,
	"incr" numeric(20,2) NULL,
	"growth_rate" numeric(20,2) NULL,
	CONSTRAINT "pk_ads_mkt_act_tsk_mon_zb" PRIMARY KEY (mkt_act_id, data_date, stat_obj)
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."ads_mkt_act_tsk_mon_zb" IS '营销活动任务监控';


-- Column comments

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."stat_obj" IS '统计对象';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."mkt_act_id" IS '营销活动ID';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."indx_code" IS '统计指标';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."base_val" IS '基准值';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."curnt_val" IS '当前值';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."incr" IS '增量';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon_zb"."growth_rate" IS '增长率';
