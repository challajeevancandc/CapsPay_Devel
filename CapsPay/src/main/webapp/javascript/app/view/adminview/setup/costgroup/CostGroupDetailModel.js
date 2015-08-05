/**
 * Admin's setup - cost group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.CostGroup' ],
	alias : 'viewmodel.setup-costgroupdetail-viewmodel',
	stores : {
		/* CostGroup store declaration */
		setupCostGroupList : {
			model : 'CapsPay.model.setup.CostGroup',
			autoLoad: false,
			remoteSort:true,
			remoteFilter:true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costGroupController/getCostGroupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});