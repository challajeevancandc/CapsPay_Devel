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
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var store = me.getStore('accruedFringesList');
		if (fringeTypeCmb.getValue()) {
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'eorId' : eorCmb.getValue(),
				'fringeTypeId' : fringeTypeCmb.getValue()
			});
			store.load();
		}
	}
});
