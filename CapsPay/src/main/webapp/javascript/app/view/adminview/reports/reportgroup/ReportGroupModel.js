/**
 * Reports - Report Group  viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroup.ReportGroupModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.reports-reportgroup-viewmodel',
	requires : [ 'CapsPay.model.reports.ReportGroup' ],
	stores : {
		reportGroupList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : true,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupController/getReportGroupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});