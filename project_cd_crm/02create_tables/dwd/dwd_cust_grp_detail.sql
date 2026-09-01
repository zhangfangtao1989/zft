CREATE TABLE "crmdm"."dwd_cust_grp_detail" (
	"cust_id" character varying(21 byte) NOT NULL,
	"creatr" character varying(20 byte) NULL,
	"cust_grp_id" character varying(40 byte) NULL,
	"persn_legal_bk_code" character varying(4 byte) NOT NULL
)TABLESPACE sys_default;

CREATE INDEX index_crmdm_dwd_cust_grp_detail_index_1 ON crmdm.dwd_cust_grp_detail USING btree (cust_id, persn_legal_bk_code) TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."dwd_cust_grp_detail" IS '客群客户明细表';



COMMENT ON COLUMN "crmdm"."dwd_cust_grp_detail"."cust_id" IS '客户编号';

COMMENT ON COLUMN "crmdm"."dwd_cust_grp_detail"."creatr" IS '创建人';

COMMENT ON COLUMN "crmdm"."dwd_cust_grp_detail"."cust_grp_id" IS '客户群编号';

COMMENT ON COLUMN "crmdm"."dwd_cust_grp_detail"."persn_legal_bk_code" IS '法人行号';
