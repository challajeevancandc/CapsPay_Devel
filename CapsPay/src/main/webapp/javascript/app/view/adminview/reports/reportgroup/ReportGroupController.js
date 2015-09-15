/**
 * Reports - Report Group ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroup.ReportGroupController',
		{
			extend : 'Ext.app.ViewController',
			//this mixin provides the save/delete/update/clear/refresh functionality on respective button click
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.reports-reportgroup-viewctrl',
			/* function to provide the copy functionality */
			onCopyBtnClick : function(btn) {
				// getting value
				var reportGroupCode = this.lookupReference('txtReportGroupCode').getValue() + " - Copy";
				var reportGroupDescription = this.lookupReference('txtDescription').getValue() + " - Copy";
				// Getting the form Object
				var reportGroupForm = this.lookupReference('reportGroupForm').getForm();
				var reportGroupGrid = this.lookupReference('reportGroupGrid');
				var formValues = reportGroupForm.getValues();
				formValues.reportGroupCode = reportGroupCode;
				formValues.description = reportGroupDescription;
				// setting id field null to insert new record in table
				formValues.reportGroupId = null;
				// code to copy record
				this.showConfirmation('Confirm that you want to copy this row to "'	+ reportGroupCode + '"?', 'Confirm?', Helper.COPY_OPERATION, reportGroupGrid, reportGroupForm, formValues);
			},
			
			//saving/updating the form
			onSaveBtnClick : function(btn) {
				debugger;
				this.currentForm = this.lookupReference('reportGroupForm');
				this.currentGrid = this.lookupReference('reportGroupGrid');
				var formFieldValues = this.currentForm.getValues();
				// update the record
				if (formFieldValues.reportGroupId != null && formFieldValues.reportGroupId != '') { 
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			
			}
		});
