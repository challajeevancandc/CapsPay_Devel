/**
 * Admin's setup - Futa Credit Reduction BCR detail viewmodel
 * 
 * @author Shaun
 * 
 */
Ext.define('CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCRModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.FutaCreditReductionBCR'],
	alias : 'viewmodel.setup-futacreditreductionbcr-viewmodel',
	stores : {
		setupFutaCreditReductionBCRList : {
			model : 'CapsPay.model.setup.FutaCreditReductionBCR',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'futaCreditReductionController/getFutaCreditReductionBCRList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});