/**
 * Reports - Report Group Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.reports.reportgroupdetail.ReportGroupDetailController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.reports-reportgroupdetail-viewctrl',
			onReportGroupSelect : function(cmb, rec, eOpts) {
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
