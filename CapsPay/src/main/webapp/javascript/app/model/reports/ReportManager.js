/**
 * Reports - ReportManager model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.reports.ReportManager', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'reportManagerId'
			},
			{
				name : 'fileName'
			},
			{
				name : 'fileExtension'
			},
			{
				name : 'reportId'
			},
			{
				name : 'reportName'
			},
			{
				name : 'userId' 	//idSecurity_user
			},
			{
				name : 'eorId'
			},
			{
				name : 'invoiceGroupId'
			},
			{
				name : 'parameters'
			},
			{
				name : 'createDatetime'
			},
			{
				name : 'reportCompleteDatetime'
			},
			{
				name : 'buildElapTime'
			},
			{
				name : 'fileServerId'
			},
			{
				name : 'reportSubmitType'
			},
			{
				name : 'isCrystal'
			},
			{
				name : 'pdfOnly'
			},
			{
				name : 'userViewable'
			},
			{
				name : 'viewedDateTime'
			},
			{
				name : 'viewerId'
			},
			{
				name : 'viewedCount'
			},
			{
				name : 'removeDatetime'
			},
			{
				name : 'reportGroupId'
			},
			{
				name : 'projectId'
			},
			{
				name : 'batchId'
			},
			{
				name : 'isError'
			}]

});