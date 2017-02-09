/**
 * Main's reports - Submit reports viewmodel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReportModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.main-reports-submitreport-viewmodel',
	requires : ['CapsPay.model.reports.Report'],
	stores : {
		// report combo store
		submitReportComboList : {
			model : 'CapsPay.model.reports.Report',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getSubmitReportComboList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
		
		projectComboList : {
			model : 'CapsPay.model.reports.ReportParams',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/populateReportParamCombo',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});