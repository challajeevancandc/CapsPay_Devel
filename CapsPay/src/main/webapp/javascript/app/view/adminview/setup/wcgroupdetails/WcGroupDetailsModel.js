/**
 * Admin's setup - w/c group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsModel', {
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
				url : 'wcGroupDetailsController/getWcGroupDetailsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wcGroupList : {
			model : 'CapsPay.model.setup.WcGroup',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupController/getWcGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wcCodeList : {
			model : 'CapsPay.model.setup.WcCode',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcCodeController/getWcCodeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});