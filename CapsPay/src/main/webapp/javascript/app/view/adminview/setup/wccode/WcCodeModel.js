/**
 * Admin's setup - W/C Code detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.wccode.WcCodeModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcCode' ],
	alias : 'viewmodel.setup-wccode-viewmodel',
	stores : {
		/* WcCode store declaration */
		setupWcCodeDetailList : {
			model : 'CapsPay.model.setup.WcCode',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcCodeController/getWcCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});