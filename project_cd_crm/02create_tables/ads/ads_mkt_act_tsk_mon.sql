
CREATE TABLE "crmdm"."ads_mkt_act_tsk_mon" (
	"data_date" character varying(8 char) NOT NULL,
	"stat_obj" character varying(20 char) NOT NULL,
	"mkt_act_id" character varying(40 char) NOT NULL,
	"cust_cnt" numeric(8,0) NULL,
	"ctkt_cover_rate" numeric(20,2) NULL,
	"plan_support_cust_cnt" numeric(8,0) NULL,
	"further_mkt_cust_cnt" numeric(8,0) NULL,
	"not_support_cust_cnt" numeric(8,0) NULL,
	"mkt_success_rate" numeric(10,2) NULL,
	CONSTRAINT "pk_ads_mkt_act_tsk_mon" PRIMARY KEY (mkt_act_id, data_date, stat_obj)
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."ads_mkt_act_tsk_mon" IS '营销活动任务监控';


-- Column comments

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."stat_obj" IS '统计对象';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."mkt_act_id" IS '营销活动ID';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."cust_cnt" IS '客户数';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."ctkt_cover_rate" IS '接触覆盖率';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."plan_support_cust_cnt" IS '拟支持客户数';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."further_mkt_cust_cnt" IS '进一步营销客户数';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."not_support_cust_cnt" IS '不予支持客户数';

COMMENT ON COLUMN "crmdm"."ads_mkt_act_tsk_mon"."mkt_success_rate" IS '营销成功率';
