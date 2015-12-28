/**
 * Client - Client Truck Loading Date detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateController',
	{
		extend : 'Ext.app.ViewController',
		/*
		 * this mixin provides the save/delete/update/clear/refresh
		 * functionality on respective button click
		 */
		mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
		alias : 'controller.client-clienttruckloadingdate-viewctrl',

		populateClientTruckLoadingDateBasedUponYear : function(cmb, rec, eOpts) {
			var me = this;
			me.resetFormFields(me.lookupReference('clientTruckLoadingDateForm'));
			// reload eor sui list based upon year
			var store = me.getStore('clientTruckLoadingDateList');
			var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
			if (clientCmb) {
				store.getProxy().setExtraParams({
					'clientId' : clientCmb.getValue(),
					'yearKey' : cmb.getValue()
				});
				store.load();
			}
			// reload client truck load date list based upon year
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		},
		// Refreshing the grid data
		onRefreshBtnClick : function(btn) {
			if(this.lookupReference('yearCmbForClientTruckLoadingDate').getRawValue().trim() == "") {
				var gridStore = this.lookupReference('clientTruckLoadingDateGrid').getStore();
				gridStore.getProxy().setExtraParams({});
			}
			this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
		},
		//overriding save functionality
		onSaveBtnClick : function(btn) {
			this.currentForm = this.lookupReference('clientTruckLoadingDateForm');
			this.currentGrid = this.lookupReference('clientTruckLoadingDateGrid');
			var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
			var formFieldValues = this.currentForm.getValues();
			formFieldValues.clientId = clientCmb.getValue();
			//Mixin - function to save the form
			if (formFieldValues.clientTruckLoadingDateId != null && formFieldValues.clientTruckLoadingDateId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		},

		/*
		 * used this viewmodel initialization function to disable
		 * the save button when viewmodel is initializing
		 */
		initViewModel : function(viewModel) {
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			if (saveBtn != undefined)
				saveBtn.setDisabled(true);
		}
	});
