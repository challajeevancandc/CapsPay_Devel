/**
 * view controller of AccruedFringes view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringesController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-accruedfringes-viewctrl',
	
	onFringeTypeSelect : function() {
		this.populateFringesBasedOnClientId();
	},
	
	onShowAllClientsChecked : function(checkbox, newValue, oldValue, eOpts) {
		this.populateFringesBasedOnClientId();
	},
		
	onShowPendingChecked : function(checkbox, newValue, oldValue, eOpts) {
		this.populateFringesBasedOnClientId();
	},
	
	populateFringesBasedOnClientId : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var store = me.getStore('accruedFringesList');
		var isPendingCb = me.lookupReference('cbIsShowPending').getValue() ? 1 : 0;
		var isClientCb = me.lookupReference('cbIsShowAllClients').getValue();
		
		if (isClientCb) {
			store.getProxy().setExtraParams({
				'clientId' : 0,
				'eorId' : eorCmb.getValue(),
				'fringeTypeId' : fringeTypeCmb.getValue(),
				'isPending' : isPendingCb
			});
			store.load();
		} else {
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'eorId' : eorCmb.getValue(),
				'fringeTypeId' : fringeTypeCmb.getValue(),
				'isPending' : isPendingCb
			});
			store.load();
		}
	}
});
