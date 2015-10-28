/**
 * Batch - Timecard Change Location Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.ChangeLocationWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.ComboModel'],
	alias : 'viewmodel.batch-changelocationwin-viewmodel',
	stores : {
		/* Change Location Timecard store declaration */
		currentProjectLocationList : {
			model : 'CapsPay.model.ComboModel',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getCurrentProjectLocationList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});