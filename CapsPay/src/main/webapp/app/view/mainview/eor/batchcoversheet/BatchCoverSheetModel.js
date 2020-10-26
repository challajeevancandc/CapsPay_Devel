Ext.define('CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-batchcoversheet-viewmodel',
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