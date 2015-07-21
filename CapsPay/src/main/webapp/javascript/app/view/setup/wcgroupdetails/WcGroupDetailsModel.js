/**
 * Admin's setup - w/c group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.wcgroupdetails.WcGroupDetailsModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcGroupDetail' ],
	alias : 'viewmodel.setup-wcgroupdetails-viewmodel',
	stores : {
		/* WcGroupDetails store declaration */
		setupWcGroupDetailsList : {
			model : 'CapsPay.model.setup.WcGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupDetailController/getWcGroupDetailsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wCGroupList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getWcGroupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wCCodeList : {
			model : 'CapsPay.model.setup.WcCode',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getWcCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});