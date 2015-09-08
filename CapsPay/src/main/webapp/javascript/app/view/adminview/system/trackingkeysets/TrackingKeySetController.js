/**
* view controller of system's trackingkeyset view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.trackingkeysets.TrackingKeySetController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-trackingkeyset-viewctrl',
    	// Saving/Updating the form
    	onSaveBtnClick : function(btn) {
    		this.currentForm = this.lookupReference('trackingKeySetForm');
    		var formFieldValues = this.currentForm.getValues();
    		if (formFieldValues.trackingKeySetId != null && formFieldValues.trackingKeySetId != '') { // update the record
    			this.saveFormDetails(this.lookupReference('trackingKeySetGrid'),this.currentForm, formFieldValues, true);
    		} else { // new record saving
    			this.saveFormDetails(this.lookupReference('trackingKeySetGrid'), this.currentForm, formFieldValues, false);
    		}
    	}

});
