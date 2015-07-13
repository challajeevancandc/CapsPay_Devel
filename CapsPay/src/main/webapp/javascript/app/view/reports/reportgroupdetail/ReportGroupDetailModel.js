/**
 * Reports - Report Group Detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.reports.reportgroupdetail.ReportGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.reports-reportgroupdetail-viewmodel',
	requires : [ 'CapsPay.model.reports.ReportGroupDetail' ],
	stores : {
		reportListBasedUponReportGroup : {
			model : 'CapsPay.model.reports.ReportGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		reportGroupList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});