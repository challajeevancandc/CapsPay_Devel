/**
 * Admin's setup - W/C Group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroupDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcGroup', 'CapsPay.model.eor.GLAccount' ],
	alias : 'viewmodel.setup-wcgroupdetail-viewmodel',
	stores : {
		/* WcGroup store declaration */
		setupWcGroupList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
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
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
		
	/* declaration end */
	}
});