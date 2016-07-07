/**
 * Project - Report Group Detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-reportgroupdetail-viewmodel',
	requires : [ 'CapsPay.model.project.ProjectReportGroupDetail'],
	stores : {
		reportGroupDetailProjectList : {
			model : 'CapsPay.model.project.ProjectReportGroupDetail',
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