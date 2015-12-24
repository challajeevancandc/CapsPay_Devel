/**
 * Client - Client Fringe Mapping detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientfringemappingdetail-viewctrl',

	onFringeRuleSelect : function(cmb, rec, eOpts) {
		var me = this;
		// reset the form
		me.resetFormFields(me.lookupReference('clientFringeMappingForm'));
		var store = me.getStore('clientFringeMappingList');
		var fringeLineStore = me.getStore('fringeLineComboList');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var fringeRuleId = me.lookupReference('fringeRuleCombo').getValue();
		// load fringe line mapping list based upon fringe rule
		// selection
		if (fringeRuleId) {
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'fringeRuleId' : fringeRuleId
			});
			store.load();
			
			fringeLineStore.getProxy().setExtraParams({
				'fringeRuleId' : fringeRuleId
			});
			fringeLineStore.load();
		
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling refresh button
				refreshBtn.setDisabled(false);
			}
		}
	},
	onDayKeySelect : function(cmb, rec, eOpts) {
		var me = this;
		if (cmb.getValue() == 'All') {
			me.lookupReference('fromRangeNumberField').setDisabled(true);
			me.lookupReference('toRangeNumberField').setDisabled(true);
		} else {
			me.lookupReference('fromRangeNumberField').setDisabled(false);
			me.lookupReference('toRangeNumberField').setDisabled(false);
		}
	},
	onMapTypeSelect : function(cmb, rec, eOpts) {
		var me = this;
		if (cmb.getValue() == 'Mask') {
			me.lookupReference('maskInfoDspField').show();
		} else {
			me.lookupReference('maskInfoDspField').hide();
		}
	},
	
	isValidFringeMap : function() {
		var me = this;
//		var textTk1Val = me.lookupReference('txtTk1Val');
		var mapTypeCombo = me.lookupReference('cmbMapType');
		var textTk1Val = me.lookupReference('txtTk1Val').getValue().toString();
		var textTk2Val = me.lookupReference('txtTk2Val').getValue().toString();
		var textTk3Val = me.lookupReference('txtTk3Val').getValue().toString();
		var textTk4Val = me.lookupReference('txtTk4Val').getValue().toString();
		var textTk5Val = me.lookupReference('txtTk5Val').getValue().toString();
		var textTk6Val = me.lookupReference('txtTk6Val').getValue().toString();
		var textTk7Val = me.lookupReference('txtTk7Val').getValue().toString();
		var textTk8Val = me.lookupReference('txtTk8Val').getValue().toString();
		var textTk9Val = me.lookupReference('txtTk9Val').getValue().toString();
		var textTk10Val = me.lookupReference('txtTk10Val').getValue().toString();
		
		
//		var regExp1 =  /^[A-Za-z0-9$&#]*$/;
		var regExp1 = /((?=.*[A-Za-z0-9])(?=.*[#$]))/;
		if (mapTypeCombo.getValue() == 'Mask') {
//			if(!me.valuesContainMaskChars(textTk1Val)) {
			if ((textTk1Val.trim().length > 0) && (!regExp1.test(textTk1Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk2Val.trim().length > 0) && (!regExp1.test(textTk2Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk3Val.trim().length > 0) && (!regExp1.test(textTk3Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk4Val.trim().length > 0) && (!regExp1.test(textTk4Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk5Val.trim().length > 0) && (!regExp1.test(textTk5Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk6Val.trim().length > 0) && (!regExp1.test(textTk6Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk7Val.trim().length > 0) && (!regExp1.test(textTk7Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk8Val.trim().length > 0) && (!regExp1.test(textTk8Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk9Val.trim().length > 0) && (!regExp1.test(textTk9Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk10Val.trim().length > 0) && (!regExp1.test(textTk10Val.trim()) ) ) {
				Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
//			}
		} else {
			//if(me.valuesContainMaskChars()) {
			if ((textTk1Val.trim().length > 0) && (regExp1.test(textTk1Val.trim())) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk2Val.trim().length > 0) && (regExp1.test(textTk2Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk3Val.trim().length > 0) && (regExp1.test(textTk3Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk4Val.trim().length > 0) && (regExp1.test(textTk4Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk5Val.trim().length > 0) && (regExp1.test(textTk5Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk6Val.trim().length > 0) && (regExp1.test(textTk6Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk7Val.trim().length > 0) && (regExp1.test(textTk7Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk8Val.trim().length > 0) && (regExp1.test(textTk8Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk9Val.trim().length > 0) && (regExp1.test(textTk9Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk10Val.trim().length > 0) && (regExp1.test(textTk10Val.trim()) ) ) {
				Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
				return false;
			}
//		}
		}
		
		if (me.lookupReference('cmbDayKeys').getValue() != 'All') {
			if (me.lookupReference('txtTk1From').getValue().length < 1) {
				Helper.showMessage('Error','You must enter tracking key from values',null,Ext.MessageBox.ERROR);
				me.lookupReference('txtTk1From').focus();
				return false;
			}
			if (me.lookupReference('txtTk1To').getValue().length < 1) {
				Helper.showMessage('Error','You must enter tracking key to values',null,Ext.MessageBox.ERROR);
				me.lookupReference('txtTk1To').focus();
				return false;
			}
		}
		return true;
	},
	
	valuesContainMaskChars : function() {
		var me = this;
//						var regExp = "/^\d{5}$/";
		var regExp1 = /^[0-9#$]*$/; // /^[a-z0-9_\$\-#\+]/i;
		var textTk1Val = me.lookupReference('txtTk1Val').getValue().toString();
//		if ((textTk1Val.trim().length > 0) && (regExp1.test(textTk1Val.trim())) ) {
		if ((textTk1Val.trim().length > 0) 
				&& ((textTk1Val.indexOf("#") != -1) || (textTk1Val.indexOf("$") != -1) ) ) {
//			textTk1Val.focus();
			return true;
		}
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientFringeMappingForm');
		me.currentGrid = me.lookupReference('clientFringeMappingGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var fringeRuleId = me.lookupReference('fringeRuleCombo').getValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.fringeRuleId = fringeRuleId;
		
		formFieldValues.fringeType = me.lookupReference('cmbFringeLine').getRawValue();
		
		if(me.currentForm.isValid() && me.isValidFringeMap()) {
			if (formFieldValues.clientFringeMappingId != null && formFieldValues.clientFringeMappingId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('clientFringeMappingForm'));
		me.lookupReference('maskInfoDspField').hide();
		me.lookupReference('fromRangeNumberField').setDisabled(false);
		me.lookupReference('toRangeNumberField').setDisabled(false);
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if(this.lookupReference('fringeRuleCombo').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('clientFringeMappingGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}
	}
});
