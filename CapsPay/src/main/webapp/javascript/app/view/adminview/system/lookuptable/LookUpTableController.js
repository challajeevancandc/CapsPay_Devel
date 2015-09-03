/**
 * This is look up table view controller
 * put all handler or listeners login here
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.system.lookuptable.LookUpTableController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-lookuptable-viewctrl',
		// Saving/Updating the form
		onSaveBtnClick : function(btn) {
			debugger;
			this.currentForm = this.lookupReference('lookUpTableForm');
			var formFieldValues = this.currentForm.getValues();
			if(this.currentForm.isValid() && this.isLookupTableValid(this.lookupReference('txtLookupName'),this.lookupReference('txtValue'))){
				if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
					this.saveFormDetails(this
							.lookupReference('lookUpTableGrid'),
							this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this
							.lookupReference('lookUpTableGrid'),
							this.currentForm, formFieldValues, false);
				}
			}
		},
		
		isLookupTableValid : function(txtLookupName, txtValue) {
			debugger;
			if(txtLookupName.getValue()==='PROJECT-SPECIAL-RULE' && txtValue.getValue().trim().length > 20) {
				Helper.showMsg('Error','For lookup name PROJECT-SPECIAL-RULE, the value must not exceed 20 characters',null,Ext.MessageBox.ERROR);
				this.lookupReference('txtValue').focus();
				return false;
			}
			return true;
		}
});
