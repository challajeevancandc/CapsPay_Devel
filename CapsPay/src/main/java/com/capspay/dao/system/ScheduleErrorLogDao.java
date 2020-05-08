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

	public void saveFmsData(ScheduleErrorLog fmsErrorLog, Map<String, String> params);

}
