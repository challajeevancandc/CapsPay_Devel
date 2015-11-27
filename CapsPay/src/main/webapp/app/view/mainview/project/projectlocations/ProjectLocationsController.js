/**
* view controller of ProjectLocations view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-projectlocations-viewctrl',
    onLocationCodeSelect : function(cmb, record, eOpts) {
    	debugger;
		this.lookupReference('txtLocationCode').setValue(record.get('locationName'));
		this.lookupReference('txtCity').setValue(record.get('city'));
		this.lookupReference('stateCmb').setValue(record.get('state'));
		this.lookupReference('zipCmb').setValue(record.get('zip'));
		this.lookupReference('countryCmb').setValue(record.get('country'));
		this.lookupReference('geoCodeCmb').setValue(record.get('geocode'));
	},
    onProjectLocationViewRender : function() {
    	var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = this.getStore('projectLocationsList');
		// load project combo based on client selection header combo
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue()
			});
			store.load();
		}
    },
    
 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('projectLocationsForm');
		this.currentGrid = this.lookupReference('projectLocationsGrid');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.projectId = projectCmb.getValue();
		if (this.lookupReference('locationNameCmb').getSelectedRecord()) {
			formFieldValues.locationCode = this.lookupReference('locationNameCmb').getSelectedRecord().get('locationCode');
		}
		if(this.currentForm.isValid()){
			if (formFieldValues.projectLocationId != null && formFieldValues.projectLocationId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
//		this.resetFormFields(this.lookupReference('projectLocationsForm')); 
	}
});
