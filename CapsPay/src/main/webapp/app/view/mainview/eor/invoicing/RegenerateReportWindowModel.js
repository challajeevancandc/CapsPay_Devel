/**
 * Project - Copy Timecard Win viewmodel
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.project.BatchCombo'],
	alias : 'viewmodel.eor-invoicing-regeneratereportwindow-viewmodel',
	stores : {
		reportGroupComboWithDetailList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupComboWithDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});