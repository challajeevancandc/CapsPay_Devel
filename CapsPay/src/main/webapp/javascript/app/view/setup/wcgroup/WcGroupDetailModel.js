/**
 * Admin's setup - W/C Group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.wcgroup.WcGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcGroup' ],
	alias : 'viewmodel.setupwcgroupdetailviewmodel',
	stores : {
		/* WcGroup store declaration */
		setupWcGroupList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getWcGroupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		revenueGlAccountList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getRevenueGlAccountList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});