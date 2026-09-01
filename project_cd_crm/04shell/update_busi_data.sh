#!/bin/sh

#########################################
# 
# 脚本名称：更新指标任务表mkt_indx_tsk的任务状态
#########################################

# 获取当前路径
basedir=$(cd "$(dirname "$0")"; pwd )
source ./etl_common.sh
etldt=$1

# 跑批完成杀死检测超时SHELL
ID=`ps -ef | grep checktimeout.sh | grep -v "grep" | awk '{print $2}'`
echo $ID
echo "---------------"
for id in $ID
do
kill -9 $id
echo "killed $id"
done
echo "---------------"



# 校验传入的参数是否为空
if [ $# -lt 1 ];then
    echo "[`date +"%Y%m%d %H:%M:%S"`][ERROR][input param error！]"
    #echo "[`date`][ERROR][存储过程调用脚本：参数传入有误！]"
    exit 1
fi

# 校验传入的参数是否符合8为日期格式

chk=$(date -d "${etldt:0:4}-${etldt:4:2}-${etldt:6:2}" +%Y%m%d 2>/dev/null)
if [ "$chk" != "$etldt" ]; then
    echo "[`date +"%Y%m%d %H:%M:%S"`][ERROR][etldt非法或非真实日期: $etldt]"
    exit 1
fi

# 更新进行中活动状态
query_sql="UPDATE crm.mkt_indx_tsk 
			  SET tsk_state = '5' --进行中
			WHERE tsk_state = '2' --审批通过
			  AND tsk_bgn_date <= ${etldt}
			  AND tsk_end_date >= ${etldt}";
run_sql_exec "${crmuser}" "${crmpwd}" "${query_sql}"

# 判断sql语句是否执行成功！
if [ $? -ne 0 ];then
    echo "更新进行中状态失败！"
    exit 1
fi

# 更新已结束活动状态
query_sql="UPDATE crm.mkt_indx_tsk 
			  SET tsk_state = '6' --已结束
			WHERE tsk_state = '2' --审批通过
			  AND tsk_end_date > ${etldt}";
run_sql_exec "${crmuser}" "${crmpwd}" "${query_sql}"

# 判断sql语句是否执行成功！
if [ $? -ne 0 ];then
    echo "更新已结束状态失败!"
    exit 1
fi

exit 0
