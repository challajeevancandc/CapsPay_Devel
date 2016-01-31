/**
* view controller of Projects view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.client.projects.ProjectsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.client-projects-viewctrl',
    requires : ['CapsPay.view.common.signatory.SignatorySearchWindow'],
   
    onFindSignatoryBtnClick : function(btn){
		//To Open the Signatory search window
		var me = this ;
		var batchSignatorySearchWindow = Ext.create('CapsPay.view.common.signatory.SignatorySearchWindow');
		var batchSignatorySearchViewController = batchSignatorySearchWindow.getController();
    	// pass parent controller to pop up window
		batchSignatorySearchViewController.parentViewController = me;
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
		var me = this;
		if (!Helper.isClientUser()) {
			me.lookupReference('defaultWorkZoneCmb').setValue(cmb.getValue());
		}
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
//    	var contractType = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientType');
    	var localIdTrackingKeySet = "";
    	if (Helper.getCurrentClientData().clientType.toUpperCase() == 'VENUE') {
    		if (localIdTrackingKeySet != cmb.getValue()) {
    			this.setDefaultTrackingKeys();
    		}
    	}
    },
    setDefaultTrackingKeys : function() {
    	var me = this;
//    	if (Helper.getCurrentClientData().isUseShowMaint == 0) {
    	me.lookupReference('tk1').show();
//    		me.lookupReference('tk1').setText("Tk 1");
//    	} else {
//    		me.lookupReference('tk1').hide();
//    	}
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
    
    setTrackingKeys : function() {
    	var me = this;
    	var trackingKeyRecord =  Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord.tk1Allow == 1) {
			me.lookupReference('tk1').show();
			me.lookupReference('tk1').setFieldLabel(trackingKeyRecord.tk1Name);
		} else {
			me.lookupReference('tk1').hide();
		}
		
		if (trackingKeyRecord.tk2Allow == 1) {
			me.lookupReference('tk2').show();
			me.lookupReference('tk2').setFieldLabel(trackingKeyRecord.tk2Name);
		} else {
			me.lookupReference('tk2').hide();
		}
		
		if (trackingKeyRecord.tk3Allow == 1) {
			me.lookupReference('tk3').show();
			me.lookupReference('tk3').setFieldLabel(trackingKeyRecord.tk3Name);
		} else {
			me.lookupReference('tk3').hide();
		}
		
		if (trackingKeyRecord.tk4Allow == 1) {
			me.lookupReference('tk4').show();
			me.lookupReference('tk4').setFieldLabel(trackingKeyRecord.tk4Name);
		} else {
			me.lookupReference('tk4').hide();
		}
		
		if (trackingKeyRecord.tk5Allow == 1) {
			me.lookupReference('tk5').show();
			me.lookupReference('tk5').setFieldLabel(trackingKeyRecord.tk5Name);
		} else {
			me.lookupReference('tk5').hide();
		}
		
		if (trackingKeyRecord.tk6Allow == 1) {
			me.lookupReference('tk6').show();
			me.lookupReference('tk6').setFieldLabel(trackingKeyRecord.tk6Name);
		} else {
			me.lookupReference('tk6').hide();
		}
		
		if (trackingKeyRecord.tk7Allow == 1) {
			me.lookupReference('tk7').show();
			me.lookupReference('tk7').setFieldLabel(trackingKeyRecord.tk7Name);
		} else {
			me.lookupReference('tk7').hide();
		}
		
		if (trackingKeyRecord.tk8Allow == 1) {
			me.lookupReference('tk8').show();
			me.lookupReference('tk8').setFieldLabel(trackingKeyRecord.tk8Name);
		} else {
			me.lookupReference('tk8').hide();
		}
		
		if (trackingKeyRecord.tk9Allow == 1) {
			me.lookupReference('tk9').show();
			me.lookupReference('tk9').setFieldLabel(trackingKeyRecord.tk9Name);
		} else {
			me.lookupReference('tk9').hide();
		}
		
		if (trackingKeyRecord.tk10Allow == 1) {
			me.lookupReference('tk10').show();
			me.lookupReference('tk10').setFieldLabel(trackingKeyRecord.tk10Name);
		} else {
			me.lookupReference('tk10').hide();
		}
    },
    
    setDefaultValue : function() {
    	if (Helper.getCurrentClientData().clientType.toUpperCase() == 'COMMERCIAL') {
			this.lookupReference('isAllowWalkingMealsCb').setValue(true);
		}
    	
    	if (Helper.getCurrentClientData().isSickTimeAccrual == '1') {
    		this.lookupReference('isSickTimeAccrualCb').setValue(true);
    	}
    	
    	if (Helper.getCurrentClientData().clientType.toUpperCase() == 'VENUE') {
    		this.lookupReference('defaultMealOutIn').show();
    		this.lookupReference('defaultOutInTimes').show();
    		this.setTrackingKeys();
    	} else {
    		this.lookupReference('defaultMealOutIn').hide();
    		this.lookupReference('defaultOutInTimes').hide();
    		this.hideTrackingKeys();
    	}
    	
    	if (Helper.getCurrentClientData() != null) {
	    	if ((!Helper.isClientUser()) 
	    			&& (Helper.getCurrentClientData().useCostcodeMapping == 1)) {
	    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(false);
	    		this.lookupReference('isUseCostcodeMappingCb').setValue(true);
	    	} else {
	    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
	    		this.lookupReference('isUseCostcodeMappingCb').setValue(false);
	    	}
	    	if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
	    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
	    		this.lookupReference('isIgnorePremiumOTCb').setValue(true);
	    	} else {
	    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(false);
	    		this.lookupReference('isIgnorePremiumOTCb').setValue(true);
	    	}
    	} else {
    		this.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
    		this.lookupReference('isUseCostcodeMappingCb').setValue(false);
    		
    		this.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
    		this.lookupReference('isIgnorePremiumOTCb').setValue(true);
    	}
    },
    
    clearFields : function() {
    	var me = this;
    	if (Helper.getCurrentClientData() != null) {
    	
	    	me.lookupReference('trackingKeySetIdCmb').setValue(Helper.getCurrentClientData().trackingKeySetId);
//	    	me.lookupReference('trackingKeySetIdCmb').setValue(Helper.getCurrentClientData().wcompTypeCode);
	    	me.lookupReference('projectSpecialRuleCb').setValue(Helper.getCurrentClientData().projectSpecialRuleId);
	    	me.lookupReference('amDepartmentCmb').setValue(Helper.getCurrentClientData().departmentId);
	    	me.lookupReference('isSickTimeAccrualCb').setValue(Helper.getCurrentClientData().isSickTimeAccrual);
	    	
	    	if (Helper.isCommercialClient()) {
	    		me.lookupReference('isWaiveMPCb').setValue(false);
	    	} else {
	    		me.lookupReference('isWaiveMPCb').setValue(Helper.getCurrentClientData().waiveMp);
	    	}
	    	
	    	me.lookupReference('isNoBillingCutOffsCb').setValue(Helper.getCurrentClientData().isNoBillingCutoffs);
	    	me.lookupReference('reportGroupIdCmb').setValue(Helper.getCurrentClientData().reportGroupId);
	    	me.lookupReference('diskFormatIdCmb').setValue(Helper.getCurrentClientData().diskFormatId);
	    	
	    	if (Helper.getCurrentClientData().waiveMp == 1) {
	    		me.lookupReference('isOptionToWaiveMPCb').setValue(true);
				me.lookupReference('isOptionToWaiveMPCb').setDisabled(true);
	    	}
	    	
	    	if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
	    		me.lookupReference('isIgnorePremiumOTCb').setValue(true);
				me.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
	    	} else {
	    		me.lookupReference('isIgnorePremiumOTCb').setValue(false);
	    		if (!Helper.isClientUser()) {
	    			me.lookupReference('isIgnorePremiumOTCb').setDisabled(false);
	    		}
	    	}
	    	
	    	me.lookupReference('isUseCostcodeMappingCb').setValue(Helper.getCurrentClientData().useCostcodeMapping);
	    	
	    	if ((Helper.getCurrentClientData().producersWeekSow == "SUNONLY")
	    			|| (Helper.getCurrentClientData().producersWeekSow == "MONONLY")) {
	    		var allowDay = 0;
	    		if (Helper.getCurrentClientData().producersWeekSow == "MONONLY") {
	    			allowDay = 1;
	    		}
	    		var disabledDays = [6];
	    		var c = 0;
	    		for (var d = 0; d <= 6; d++) {
	    			if (d != allowDay) {
	    				disabledDays[c] = d;
	    				c++;
	    			}
	    		}
	    		me.lookupReference('txtStartOfProducersWeek').setDisabledDays(disabledDays);
   			} else {
   				me.lookupReference('txtStartOfProducersWeek').setDisabledDays();
	    	}
    	}
    	me.setDefaultValue();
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
		
		if (Helper.isClientUser()) {
			this.lookupReference('projectForm2').setVisible(false);
		} else {
			if (Helper.isCommercialClient()) {
				this.lookupReference('isWaiveMPCb').show();
				this.lookupReference('hiddendisplay').hide();
			}
		}
		if (Helper.isClientUser()) {
			this.lookupReference('txtCreditTerms').hide();
			this.lookupReference('creditTermsHiddenDsp').show();
		} else {
			this.lookupReference('txtCreditTerms').show();
			this.lookupReference('creditTermsHiddenDsp').hide();
		}
		
		this.clearFields();
		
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
		formFieldValues.isExternalUser = 0; //if External user then mail will send 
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
		if (me.currentForm.isValid() && this.isValidate()) {
			if (formFieldValues.projectId != null && formFieldValues.projectId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
		
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('projectsForm'));
		this.clearFields();
	},
	
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference('projectsGrid'),	this.lookupReference('projectsForm'));
		this.clearFields();
	},
	
	isValidate : function() {
		var me = this;
		//me.lookupReference('').getValue()
		var plocation1 = me.lookupReference('cmbLocationId1');
		var plocation2 = me.lookupReference('cmbLocationId2');
		var plocation3 = me.lookupReference('cmbLocationId3');
		var plocation4 = me.lookupReference('cmbLocationId4');
		var plZip1 = me.lookupReference('cmbZip1');
		var plZip2 = me.lookupReference('cmbZip2');
		var plZip3 = me.lookupReference('cmbZip3');
		var plZip4 = me.lookupReference('cmbZip4');
		if (plocation1.getValue() < 1) {
			Helper.showMessage('Error','You must select at least one Project Location before saving',null,Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}
		
		if ((plocation1.getRawValue().length == 0)
				&& ((plocation2.getRawValue().length > 0)
						|| (plocation3.getRawValue().length > 0)
						|| (plocation4.getRawValue().length > 0))) {
			Helper.showMessage('Error','You must enter Project Locations without any gaps',null,Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}
		
		if ((plocation1.getRawValue().length > 0)
				&& ((plocation2.getRawValue() == plocation1.getRawValue()) && (plZip2.getValue() == plZip1.getValue()))
				|| ((plocation3.getRawValue() == plocation1.getRawValue()) && (plZip3.getValue() == plZip1.getValue()))
				|| ((plocation4.getRawValue() == plocation1.getRawValue()) && (plZip4.getValue() == plZip1.getValue()))) {
			Helper.showMessage('Error','You must not enter duplicate Project Locations',null,Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}
		
		if ((plocation2.getRawValue().length == 0)
				&& ((plocation3.getRawValue().length > 0)
						|| (plocation4.getRawValue().length > 0))) {
			Helper.showMessage('Error','You must enter Project Locations without any gaps',null,Ext.MessageBox.ERROR);
			plocation2.focus();
			return false;
		}
		
		if ((plocation2.getRawValue().length > 0)
				&& ((plocation3.getRawValue() == plocation2.getRawValue()) && (plZip3.getValue() == plZip2.getValue())
				|| ((plocation4.getRawValue() == plocation2.getRawValue()) && (plZip4.getValue() == plZip2.getValue())))) {
			Helper.showMessage('Error','You must not enter duplicate Project Locations',null,Ext.MessageBox.ERROR);
			plocation2.focus();
			return false;
		}
		
		if ((plocation3.getRawValue().length == 0)
				&& (plocation4.getRawValue().length > 0)) {
			Helper.showMessage('Error','You must enter Project Locations without any gaps',null,Ext.MessageBox.ERROR);
			plocation3.focus();
			return false;
		}
		
		if ((plocation3.getRawValue().length > 0)
				&& ((plocation4.getRawValue() == plocation3.getRawValue()) && (plZip4.getValue() == plZip3.getValue()))) {
			Helper.showMessage('Error','You must not enter duplicate Project Locations',null,Ext.MessageBox.ERROR);
			plocation3.focus();
			return false;
		}
		
		if ((plocation1.getRawValue().length > 0)
				&& (plZip1.getValue() == null)) {
			Helper.showMessage('Error','You must enter a zip code for each Project Location',null,Ext.MessageBox.ERROR);
			plZip1.focus();
			return false;
		}
		if ((plocation2.getRawValue().length > 0)
				&& (plZip2.getValue() == null)) {
			Helper.showMessage('Error','You must enter a zip code for each Project Location',null,Ext.MessageBox.ERROR);
			plZip2.focus();
			return false;
		}
		if ((plocation3.getRawValue().length > 0)
				&& (plZip3.getValue() == null)) {
			Helper.showMessage('Error','You must enter a zip code for each Project Location',null,Ext.MessageBox.ERROR);
			plZip3.focus();
			return false;
		}
		if ((plocation4.getRawValue().length > 0)
				&& (plZip4.getValue() == null)) {
			Helper.showMessage('Error','You must enter a zip code for each Project Location',null,Ext.MessageBox.ERROR);
			plZip4.focus();
			return false;
		}
		return true;
	}
});
