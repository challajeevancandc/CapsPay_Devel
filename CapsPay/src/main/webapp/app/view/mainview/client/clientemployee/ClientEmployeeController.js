/**
 * view controller of ClientEmployee view
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployeeController',
{
	extend : 'Ext.app.ViewController',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientemployee-viewctrl',
	
	populateClientEmployeeListBasedUponClient : function(component, eOpts) {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientEmployeeListStore = me.getStore('clientEmployeeList');
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
		// load cost group combo based on eor selection header combo
		if (clientCmb.getValue()) {
			clientEmployeeListStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'lastName' : component.searchText
			});
			clientEmployeeListStore.load();
		}
		saveBtn.setDisabled(false);
		deleteBtn.setDisabled(true);
	},
	
	/*onRefreshBtnClick : function(btn) {
		var me = this;
		me.populateClientEmployeeListBasedUponClient(); 
	},*/
	// Save Button
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientEmployeeForm');
		me.currentGrid = me.lookupReference('clientEmployeeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		// Need to be Changed
		var txtSsn = me.lookupReference('txtSsn').getValue();
		var txtSsn1 = txtSsn.replace("-", "");
		formFieldValues.ssn = txtSsn1.replace("-", "");
		formFieldValues.clientId = clientHeaderCmb.getValue();
		
		// Mixin - function to save the form/update the record
		if (formFieldValues.clientEmployeeId != null && formFieldValues.clientEmployeeId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},
	// EOR - Employee Button 
	onEOREmpBtnClick : function(btn) {
		var me = this;
		Helper.showScreen("EOR Employee ","EOR Employee ", "table-icon",'eor-eoremployee', me); 
	}
});
