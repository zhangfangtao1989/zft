

CREATE TABLE "crmdm"."dwd_salon_cust_dtl" (
	"act_id" character varying(40 char) NOT NULL,
	"core_cust_id" character varying(20 char) NOT NULL
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."dwd_salon_cust_dtl" IS '开始时间到结束后三十天内的沙龙客户';


-- Column comments

COMMENT ON COLUMN "crmdm"."dwd_salon_cust_dtl"."act_id" IS '活动ID';

COMMENT ON COLUMN "crmdm"."dwd_salon_cust_dtl"."core_cust_id" IS '客户号';
