/**
 * Project - Copy Timecard Win viewmodel
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.project.batches.CopyToDiffProjectWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.project.BatchCombo'],
	alias : 'viewmodel.project-batches-copytodiffprojectwindow-viewmodel',
	stores : {
		/* Copy Timecard store declaration */
		targetedBatchComboList : {
			model : 'CapsPay.model.project.BatchCombo',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});