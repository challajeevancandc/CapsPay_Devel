/**
 * Admin's setup - W/C Code detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.wccode.WcCodeDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcCode' ],
	alias : 'viewmodel.setupwccodedetailviewmodel',
	stores : {
		/* WcCode store declaration */
		setupWcCodeDetailList : {
			model : 'CapsPay.model.setup.WcCode',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcCodeController/getWcCodeDetailList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});