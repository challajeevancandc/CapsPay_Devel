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
				var me = this;
				me.lookupReference('reportGroupDetailForm').reset();
				//get the store object
				var store = me.getStore('reportListBasedUponReportGroup');
				// load report list based upon report group
				Helper.getStoreRecordsBasedUponId(store, cmb);
				// Searching the save button
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
				var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
				if (refreshBtn) {
					// enabling refresh button
					refreshBtn.setDisabled(false);
				}
			},
			
			//overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('reportGroupDetailForm');
				this.currentGrid = this.lookupReference('reportGroupDetailGrid');
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.reportGroupId = this.lookupReference('gridReportGroupCmb').getValue();
				formFieldValues.reportName = this.lookupReference('reportCmb').getRawValue();
				formFieldValues.reportCode = this.lookupReference('reportCmb').getSelectedRecord().get('reportCode');
				//Mixin - function to save the form
				// update the record
				if(this.currentForm.isValid()) {
					if (formFieldValues.reportGroupDetailId != null && formFieldValues.reportGroupDetailId != '') { 
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
					} else { // new record saving
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
					}
				}
			},
			/*
			 * used this viewmodel initialization function to disable the save
			 * button when viewmodel is initializing
			 */
			initViewModel : function(viewModel) {
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
				//var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
				if (saveBtn != undefined) {
					saveBtn.setDisabled(true);
				}
				/*if (refreshBtn != undefined) {
					refreshBtn.setDisabled(true);
				}*/
			}
		});
