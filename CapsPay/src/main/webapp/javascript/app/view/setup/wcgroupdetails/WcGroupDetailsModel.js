/**
 * Admin's setup - w/c group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.wcgroupdetails.WcGroupDetailsModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.WcGroupDetail' ],
	alias : 'viewmodel.setupwcgroupdetailsviewmodel',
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
			model : 'CapsPay.model.setup.WcGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupDetailController/getWcGroupList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		wCGroupStateList : {
			model : 'CapsPay.model.setup.WcGroupDetail',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'wcGroupDetailController/getWcGroupStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});