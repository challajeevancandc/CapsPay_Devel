/**
 * Batch - Timecard Change Location Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.project.ProjectLocationCombo'],
	alias : 'viewmodel.batch-changelocationwindow-viewmodel',
	stores : {
		/* Change Location Timecard store declaration */
		targetedLocationComboList : {
			model : 'CapsPay.model.project.ProjectLocationCombo',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'projectLocationController/getProjectLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});