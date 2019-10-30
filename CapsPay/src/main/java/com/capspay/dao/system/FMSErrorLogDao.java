/**
 * 
 */
package com.capspay.dao.system;

import java.util.Map;

import com.capspay.model.system.FMSErrorLog;

/**
 * @author vyella
 *
 */
public interface FMSErrorLogDao {

	public void saveFmsData(FMSErrorLog fmsErrorLog);

	public void saveFmsBulkData(Map<Long, String> errorMap);

}
