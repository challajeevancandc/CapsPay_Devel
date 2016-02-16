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
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.populateFringesBasedOnClientId();
	},

	populateFringesBasedOnClientId : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var accruedFringesStore = me.getStore('accruedFringesList');
		var showPendingBatches = me.lookupReference('cbIsShowPending').getValue() ? 1 : 0;
		var showAllClients = me.lookupReference('cbIsShowAllClients').getValue() ? 1 : 0;
		accruedFringesStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue() ? clientCmb.getValue() : 0,
			'eorId' : eorCmb.getValue(),
			'fringeTypeId' : fringeTypeCmb.getValue(),
			'showPendingBatches' : showPendingBatches,
			'showAllClients' : showAllClients
		});
		accruedFringesStore.load();

	}
});
