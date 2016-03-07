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
				var me=this;
				var reportGroupCode = me.lookupReference('txtReportGroupCode').getValue();
				if (reportGroupCode.length > 14) {
					reportGroupCode = reportGroupCode.substring(0, 13)+ " - Copy";
				} else {
					reportGroupCode = reportGroupCode+ " - Copy";
				}
				var reportGroupDescription = this.lookupReference('txtDescription').getValue() + " - Copy";
				// Getting the form Object
				var reportGroupForm = this.lookupReference('reportGroupForm').getForm();
				var reportGroupGrid = this.lookupReference('reportGroupGrid');
				var formValues = reportGroupForm.getValues();
				formValues.reportGroupCode = reportGroupCode;
				formValues.description = reportGroupDescription;
				formValues.oldReportGroupId = this.lookupReference('txtReportGroupId').getValue();
				// setting id field null to insert new record in table
				formValues.reportGroupId = null;
				formValues.isCopyReportGroup = 1;
				// code to copy record
				this.showConfirmation('Confirm that you want to copy this row to "'	+ reportGroupCode + '"?', 'Confirm', Helper.COPY_OPERATION, reportGroupGrid, reportGroupForm, formValues);
			},
/*			onCopyBtnClick : function(){
				var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
				var copyCostGroupName = this.lookupReference('costGroupField').getValue()+ " - Copy";
				var copyCostGroupDescription = this.lookupReference('descriptionField').getValue()+ " - Copy";
				// Getting the form Object
				var costGroupForm = this.lookupReference('costGroupForm').getForm();
				var formValues = costGroupForm.getValues();
				formValues.costGroup = copyCostGroupName;
				formValues.description = copyCostGroupDescription;
				formValues.eorId = eorCmb.getValue();
				formValues.oldCostGroupId = this.lookupReference('txtCostGroupId').getValue();
				// setting id field null to insert newformValues.eorId = eorCmb.getValue(); record in table
				formValues.costGroupId = null;
				formValues.isCopyCostGroup = 1;
				// code to copy record
				this.showConfirmation('Do you want to copy Cost code group to  "'+ copyCostGroupName + '"?', 'Confirm?',Helper.COPY_OPERATION,
						this.lookupReference('costGroupGrid'),costGroupForm, formValues);
			}*/
			//saving/updating the form
			onSaveBtnClick : function(btn) {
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
