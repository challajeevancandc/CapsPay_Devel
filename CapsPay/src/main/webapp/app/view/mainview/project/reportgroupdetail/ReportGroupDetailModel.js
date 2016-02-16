/**
 * Project - Report Group Detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ReportGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-reportgroupdetail-viewmodel',
	requires : [ 'CapsPay.model.project.ReportGroupDetail'],
	stores : {
		reportGroupDetailProjectList : {
			model : 'CapsPay.model.project.ReportGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'reportGroupDetailProjectController/getReportGroupDetailProjectList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});