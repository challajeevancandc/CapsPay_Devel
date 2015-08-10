/**
 * Main -> EOR - consolidate detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.main-eor-consolidate-viewmodel',
	requires : [ 'CapsPay.model.eor.Consolidate' ],
	stores : {
		consolidateBatchList : {
			model : 'CapsPay.model.eor.Consolidate',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'consolidateController/getConsolidatedBatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		officeList : {
			fields : [ {
				name : 'type'
			}, {
				name : 'name'
			} ],
			data : [ {
				type : 'APCheck',
				name : 'AP Check'
			}, {
				type : 'EFT',
				name : 'EFT'
			} ]
		},
		clientParentList : {
			fields : [ {
				name : 'value'
			}, {
				name : 'name'
			} ],
			data : [ {
				value : '2013',
				name : '2013'
			}, {
				value : '2014',
				name : '2014'
			} ]
		},
		billingPoolList : {
			fields : [ {
				name : 'value'
			}, {
				name : 'name'
			} ],
			data : [ {
				value : '2013',
				name : '2013'
			}, {
				value : '2014',
				name : '2014'
			} ]
		}
	}

});