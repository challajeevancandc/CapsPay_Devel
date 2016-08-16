/**
 * Reports - Report Group Detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.reports-reportgroupdetail-viewmodel',
	requires : ['CapsPay.model.reports.ReportGroupDetail', 'CapsPay.model.reports.Report', 'CapsPay.model.reports.ReportGroup'],
	stores : {
		reportListBasedUponReportGroup : {
			model : 'CapsPay.model.reports.ReportGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupDetailController/getReportGroupDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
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
		},
		reportList : {
			model : 'CapsPay.model.reports.Report',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupDetailController/getReportComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});