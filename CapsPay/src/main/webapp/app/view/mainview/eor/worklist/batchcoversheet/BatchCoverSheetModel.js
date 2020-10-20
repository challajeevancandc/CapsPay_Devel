Ext.define('CapsPay.view.mainview.eor.worklist.batchcoversheet.BatchCoverSheetModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-worklist-batchcoversheet-viewmodel',
	requires : ['CapsPay.model.eor.BatchCoverSheet'],
	stores : {
		getBatchCoverSheetData : {
			model : 'CapsPay.model.eor.BatchCoverSheet',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workListController/getBatchCoverSheetDataByBatchId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});