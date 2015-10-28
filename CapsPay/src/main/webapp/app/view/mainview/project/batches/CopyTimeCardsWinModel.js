/**
 * Project - Copy Timecard Win viewmodel
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.project.batches.CopyTimeCardsWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.ComboModel'],
	alias : 'viewmodel.project-copytimecardswin-viewmodel',
	stores : {
		/* Copy Timecard store declaration */
		targetedBatchList : {
			model : 'CapsPay.model.ComboModel',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getTargetedBatchListList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});