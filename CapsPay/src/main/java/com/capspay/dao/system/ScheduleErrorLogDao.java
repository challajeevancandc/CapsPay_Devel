/**
 * 
 */
package com.capspay.dao.system;

import java.util.Map;

import com.capspay.model.system.ScheduleErrorLog;

/**
 * @author vyella
 *
 */
public interface ScheduleErrorLogDao {

	public void saveErrorLogData(ScheduleErrorLog scheduleErrorLog, Map<String, String> params);

	public void saveErrorLogData(ScheduleErrorLog autoFundsErrorLog, Map<String, String> params);

}
