/**
 * Reports - Report Group  viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.reports.reportgroup.ReportGroupModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.reports-reportgroup-viewmodel',
	requires : [ 'CapsPay.model.reports.ReportGroup' ],
	stores : {
		reportGroupList : {
			model : 'CapsPay.model.reports.ReportGroup',
			autoLoad : false,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});