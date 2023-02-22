/**
 * Reports - Upload Report viewmodel.
 * 
 * @author Khusab
 */

Ext.define('CapsPay.view.adminview.reports.uploadreport.UploadReportModel', {
	extend: 'Ext.app.ViewModel',
	alias: 'viewmodel.reports-uploadreport-viewmodel',
	requires: ['CapsPay.model.reports.UploadReport', 'CapsPay.model.reports.Report'],
	stores: {
		reportListUploadToFmsOrNot: {
			model: 'CapsPay.model.reports.UploadReport',
			autoLoad: true,
			autoDestroy: true,
			proxy: {
				type: 'ajax',
				url: 'uploadReportController/getUploadReportList',
				reader: {
					type: 'json',
					rootProperty: ''
				}
			}
		},
		reportList: {
			model: 'CapsPay.model.reports.Report',
			autoLoad: true,
			autoDestroy: true,
			proxy: {
				type: 'ajax',
				url: 'reportGroupDetailController/getReportComboList',
				reader: {
					type: 'json',
					rootProperty: ''
				}
			}
		}
	}

});