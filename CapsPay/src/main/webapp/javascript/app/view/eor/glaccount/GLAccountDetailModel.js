/**
 * Admin's eor - GL Account detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.eor.glaccount.GLAccountDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.eor.GLAccount' ],
	alias : 'viewmodel.eor-glaccountdetail-viewmodel',
	stores : {
		/* WcCode store declaration */
		eorGlAccountDetailList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});