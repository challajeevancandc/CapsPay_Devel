/**
* view controller of Projects view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.client.projects.ProjectsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.client-projects-viewctrl',
    requires : ['CapsPay.view.mainview.client.projects.ProjectSignatorySearchWindow'],
   
    onFindSignatoryBtnClick : function(btn){
		//To Open the vendor search window
		var me = this ;
		var signatorySearchWindow = Ext.create('CapsPay.view.mainview.client.projects.ProjectSignatorySearchWindow');
		var signatorySearchViewController = signatorySearchWindow.getController();
    	// pass parent controller to pop up window
		signatorySearchViewController.parentViewController = me;
	},
	
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('projectsForm'));
		this.setDefaultValue();
	},
	
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference('projectsGrid'), this.lookupReference('projectsForm'));
		this.setDefaultValue();
	},
	
	onProjectTypeSelect : function(cmb, record, eOpts) {
		var contractType = this.lookupReference('contractTypeCmb').getRawValue();
		if (contractType == "COMMERCIAL") {
			this.lookupReference('isWaiveMPCb').hide();
			this.lookupReference('hiddendisplay').show();
		} else {
			this.lookupReference('isWaiveMPCb').show();
			this.lookupReference('hiddendisplay').hide();
		}
	},
	
    isWaiveMPCheck : function(checkbox, newValue, oldValue, eOpts) {
    	var me = this;
		if (newValue) {
			me.lookupReference('isOptionToWaiveMPCb').setValue(true);
			me.lookupReference('isOptionToWaiveMPCb').setDisabled(true);
		} else {
			me.lookupReference('isOptionToWaiveMPCb').setValue(true);
			me.lookupReference('isOptionToWaiveMPCb').setDisabled(false);
		}
    },
    
    onTrackingKeySetSelect : function(cmb, rec, eOpts) {
    	var contractType = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientType');
    	var localIdTrackingKeySet = "";
    	if (contractType == 'VENUE') {
    		if (localIdTrackingKeySet != cmb.getValue()) {
    			this.setTrackingKeys();
    		}
    	}
    },
    setTrackingKeys : function() {
    	var me = this;
    	me.lookupReference('tk1').show();
    	me.lookupReference('tk2').show();
    	me.lookupReference('tk3').show();
    	me.lookupReference('tk4').show();
    	me.lookupReference('tk5').show();
    	me.lookupReference('tk6').show();
    	me.lookupReference('tk7').show();
    	me.lookupReference('tk8').show();
    	me.lookupReference('tk9').show();
    	me.lookupReference('tk10').show();
    },
    hideTrackingKeys : function() {
    	var me = this;
    	me.lookupReference('tk1').hide();
    	me.lookupReference('tk2').hide();
    	me.lookupReference('tk3').hide();
    	me.lookupReference('tk4').hide();
    	me.lookupReference('tk5').hide();
    	me.lookupReference('tk6').hide();
    	me.lookupReference('tk7').hide();
    	me.lookupReference('tk8').hide();
    	me.lookupReference('tk9').hide();
    	me.lookupReference('tk10').hide();
    },
    
    setDefaultValue : function() {
    	var trackingKeySetId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('trackingKeySetId');
    	var amDepartment = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('amDept');
    	var reportGroupId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('reportGroupId');
    	var diskFormatId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('diskFormatId');
    	var contractType = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientType');
    	var isSickTimeAccrual = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('isSickTimeAccrual');
    	var useCostcodeMapping = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('useCostcodeMapping');
    	var ignorePremiumOt = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('ignorePremiumOt');
    	var isUseShowMaint = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('isUseShowMaint');
    	
    	this.lookupReference('trackingKeySetIdCmb').setValue(trackingKeySetId);
    	this.lookupReference('amDepartmentCmb').setValue(amDepartment);
    	this.lookupReference('reportGroupIdCmb').setValue(reportGroupId);
    	this.lookupReference('diskFormatIdCmb').setValue(diskFormatId);
    	
    	if (contractType == 'COMMERCIAL') {
			this.lookupReference('isAllowWalkingMealsCb').setValue(true);
		}
    	
    	if (isSickTimeAccrual == '1') {
    		this.lookupReference('isSickTimeAccrualCb').setValue(true);
    	}
    	
    	if (contractType == 'VENUE') {
    		this.lookupReference('defaultMealOutIn').show();
    		this.lookupReference('defaultOutInTimes').show();
    	} else {
    		this.lookupReference('defaultMealOutIn').hide();
    		this.lookupReference('defaultOutInTimes').hide();
    	}
    	
    	if ((contractType == 'VENUE') && (isUseShowMaint == '0')) {
    		this.setTrackingKeys();
    	} else {
    		this.hideTrackingKeys();
    	}
    	
    	if (Ext.ComponentQuery.query('#headerClientComboItemId')[0]) {
	    	if (useCostcodeMapping == '1') {
	    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(false);
	    		this.lookupReference('isUseCostcodeMappingCb').setValue(false);
	    	} else {
	    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
	    		this.lookupReference('isUseCostcodeMappingCb').setValue(false);
	    	}
	    	if (ignorePremiumOt == '1') {
	    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
	    		this.lookupReference('isIgnorePremiumOTCb').setValue(true);
	    	} else {
	    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(false);
	    		this.lookupReference('isIgnorePremiumOTCb').setValue(false);
	    	}
    	} else {
    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
    		this.lookupReference('isUseCostcodeMappingCb').setValue(false);
    		
    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
    		this.lookupReference('isIgnorePremiumOTCb').setValue(true);
    	}
    },
    
    initViewModel : function(viewModel) {
		var store = viewModel.getStore('projectsList');
		var contractTypeStore = viewModel.getStore('projectTypeList');
		var billingStore = viewModel.getStore('clientBillingContactComboList');
		var clientProdJobNumberStore = viewModel.getStore('clientProdJobNumberComboList');
		var projectLocationStore = viewModel.getStore('projectLocationComboList');
		
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		
		this.setDefaultValue();
		
		if(clientCmb.getValue()){
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			store.load();
			
			billingStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			billingStore.load();
			
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			clientProdJobNumberStore.load();
			
			projectLocationStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			projectLocationStore.load();
		}
		
		if(projectCmb.getValue()){
			contractTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue()
			});
			contractTypeStore.load();
		} else {
			contractTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			contractTypeStore.load();
		}
		
		var costGroupStore = this.getStore('costGroupComboList');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			costGroupStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			costGroupStore.load();
		}
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectsForm');
		me.currentGrid = me.lookupReference('projectsGrid');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientName = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientName');
		var userIdPrefix = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('userIdPrefix');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientCmb.getValue();
		formFieldValues.clientName = clientName;
		formFieldValues.userIdPrefix = userIdPrefix;
		//Project Location 1 record
		if (me.lookupReference('cmbLocationId1').getSelectedRecord()) {
			formFieldValues.locationState1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('state');
			formFieldValues.locationGeocode1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('country');
		}
		//Project Location 2 record
		if (me.lookupReference('cmbLocationId2').getSelectedRecord()) {
			formFieldValues.locationState2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('state');
			formFieldValues.locationGeocode2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('country');
		}
		//Project Location 3 record
		if (me.lookupReference('cmbLocationId3').getSelectedRecord()) {
			formFieldValues.locationState3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('state');
			formFieldValues.locationGeocode3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('country');
		}
		//Project Location 4 record
		if (me.lookupReference('cmbLocationId4').getSelectedRecord()) {
			formFieldValues.locationState4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('state');
			formFieldValues.locationGeocode4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('country');
		}
		if (me.currentForm.isValid()) {
			if (formFieldValues.projectId != null && formFieldValues.projectId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
	
});
