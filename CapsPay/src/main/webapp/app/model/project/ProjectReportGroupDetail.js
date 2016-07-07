/**
 * Project - Report Group Detail Model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectReportGroupDetail', {
	extend : 'Ext.data.Model',
	//idProperty : 'reportGroupDetailProjectId',
	fields : [
			{
				name : 'reportGroupDetailProjectId',
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
				
			},
			{
				name : 'reportName',
				type : 'string'
				
			},
			{
				name : 'isBreakOnCostCode',
				type : 'int'
			},
			{
				name : 'reportOrder',
				type : 'int'
			},
			{
				name : 'batchCopies',
				type : 'int'
			},
			{
				name : 'editCopies',
				type : 'int'
			},
			{
				name : 'invoiceCopies',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			}, {
				name : 'updateUser',
				type : 'int'
			}]
});