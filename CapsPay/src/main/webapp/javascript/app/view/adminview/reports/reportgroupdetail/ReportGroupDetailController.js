/**
 * Reports - Report Group Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.reports-reportgroupdetail-viewctrl',
			onReportGroupSelect : function(cmb, rec, eOpts) {
				debugger;
				var store = this.getStore('reportListBasedUponReportGroup');
				// load report list based upon report group
				Helper.getStoreRecordsBasedUponId(store, cmb);
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						this.getView())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
			},
			
			//overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('reportGroupDetailForm');
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.reportGroupId = this.lookupReference('gridReportGroupCmb').getValue();
				formFieldValues.updateUser = 8818;
				//Mixin - function to save the form
				if (formFieldValues.reportGroupDetailId != null && formFieldValues.reportGroupDetailId != '') { // update the record
					this.saveFormDetails(this.lookupReference('reportGroupDetailGrid'),
							this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.lookupReference('reportGroupDetailGrid'),
							this.currentForm, formFieldValues, false);
				}
			},
			/*
			 * used this viewmodel initialization function to disable the save
			 * button when viewmodel is initializing
			 */
			initViewModel : function(viewModel) {
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						this.getView())[0];
				if (saveBtn != undefined)
					saveBtn.setDisabled(true);
			}
		});
