/**
 * Reports - ReportManager model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.reports.ReportManager', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'fileName'
			},
			{
				name : 'fileExt'
			},
			{
				name : 'idReport'
			},
			{
				name : 'idReportName'
			},
			{
				name : 'idUser' 	//idSecurity_user
			},
			{
				name : 'ideor'
			},
			{
				name : 'idInvoiceGroup'
			},
			{
				name : 'params'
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
				name : 'idFileServer'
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
				name : 'idViewer'
			},
			{
				name : 'viewedCount'
			},
			{
				name : 'removeDatetime'
			},
			{
				name : 'idReportGroup'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'isError'
			}]

});