/**
 * Main -> EOR - consolidate detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.main-eor-consolidate-viewmodel',
			requires : [ 'CapsPay.model.eor.Consolidate',
					'CapsPay.model.setup.Office' ],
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
				consolidateOfficeComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'officeController/getOfficeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				consolidateClientParentComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'clientController/getClientParentComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				consolidateBillingPoolComboList : {
					model : 'CapsPay.model.setup.Office',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'clientController/getBillingPoolComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});