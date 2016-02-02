/**
 * Reports - ReportManager model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.reports.ReportManager', {
	extend : 'Ext.data.Model',
	idProperty : 'reportManagerId',
	fields : [
			{
				name : 'reportManagerId',
				type : 'int'
			},
			{
				name : 'fileName',
				type : 'string'
			},
			{
				name : 'fileExt',
				type : 'string'
			},
			{
				name : 'reportId',
				type : 'string'
			},
			{
				name : 'reportName',
				type : 'string'
			},
			{
				name : 'userId' ,//idSecurity_user
				type : 'string' 
			},
			{
				name : 'eorId',
				type : 'string' 
			},
			{
				name : 'invoiceGroupId',
				type : 'string' 
			},
			{
				name : 'parameters',
				type : 'string' 
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'reportCompleteDatetime',
				type : 'date' 
			},
			{
				name : 'buildElapTime',
				type : 'string' 
			},
			{
				name : 'fileServerId',
				type : 'string' 
			},
			{
				name : 'reportSubmitType',
				type : 'string' 
			},
			{
				name : 'isCrystal',
				type : 'int' 
			},
			{
				name : 'pdfOnly',
				type : 'int'
			},
			{
				name : 'userViewable',
				type : 'int'
			},
			{
				name : 'viewedDateTime',
				type : 'date' 
			},
			{
				name : 'viewerId',
				type : 'int' 
			},
			{
				name : 'viewedCount',
				type : 'int' 
			},
			{
				name : 'removeDatetime',
				type : 'date' 
			},
			{
				name : 'reportGroupId',
				type : 'int' 
			},
			{
				name : 'projectId',
				type : 'int' 
			},
			{
				name : 'batchId',
				type : 'int' 
			},
			{
				name : 'isError',
				type : 'int' 
			}]

});