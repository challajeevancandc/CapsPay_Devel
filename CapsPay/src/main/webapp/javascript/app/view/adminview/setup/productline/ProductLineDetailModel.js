/**
 * Admin's setup - product line detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.productline.ProductLineDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.ProductLine' ],
	alias : 'viewmodel.setup-productlinedetail-viewmodel',
	stores : {
		/* ProductLine store declaration */
		setupProductLineList : {
			model : 'CapsPay.model.setup.ProductLine',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'productLineController/getProductLineList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});