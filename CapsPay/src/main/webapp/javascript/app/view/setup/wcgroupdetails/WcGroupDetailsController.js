/**
 * Admin's setup - w/c group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wcgroupdetails.WcGroupDetailsController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setupwcgroupdetailsctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFn' ],
			onWcGroupDetailsSelect : function(view, selectedRecord, item,
					index, event) {
				if (selectedRecord != undefined) {
					// Getting the form Object
					var wcGroupDetailsForm = this
							.lookupReference('setupwcgroupdetailsform');
					wcGroupDetailsForm.loadRecord(selectedRecord);
					// calling this mixin function to enable the toolbar buttons
					// like
					// save/delete/duplicate
					this.enableButtonsOnRecordSelection(wcGroupDetailsForm);
				}
			},
			onWcGroupSelect : function(cmb, rec, eOpts) {
				var store = this.getStore('wCGroupStateList');
				// load state based upon w/c group selection
				Helper.getStoreRecordsBasedUponId(store, cmb);
				/*
				 * // Searching the save button var saveBtn =
				 * Ext.ComponentQuery.query('button[text="Save"]', cmb.up(
				 * 'tabpanel').getActiveTab())[0]; if (saveBtn) { // enabling
				 * save button saveBtn.setDisabled(false); }
				 */
			},
			onWcGroupStateSelect : function(cmb, rec, eOpts) {
				var store = this.getStore('setupWcGroupDetailsList');
				// load w/c group details based upon state
				Helper.getStoreRecordsBasedUponId(store, cmb);
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						cmb.up('tabpanel').getActiveTab())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
			},
			onWcCodeSelect : function(cmb, rec, eOpts) {
				this.lookupReference('wcCodeDescription').setValue(
						cmb.getRawValue());
			},
			// used this viewmodel initialization function to disable the save
			// button when viewmodel is initializing
			initViewModel : function(viewModel) {
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						this.getView())[0];
				if (saveBtn != undefined)
					saveBtn.setDisabled(true);
			}
		});
