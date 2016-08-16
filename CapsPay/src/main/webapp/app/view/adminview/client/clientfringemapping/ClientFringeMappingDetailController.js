/**
 * Client - Client Fringe Mapping detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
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

	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord != undefined) {
			if (trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('tk1Name').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Range').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1ValColumn').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1FromColumn').setText("FROM: " + trackingKeyRecord.tk1Name);
				me.lookupReference('tk1ToColumn').setText("TO: " + trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Range').show();
				me.lookupReference('tk1From').show();
				me.lookupReference('tk1To').show();
				me.lookupReference('tk1Name').show();
				me.lookupReference('tk1Val').show();
				me.lookupReference('tk1ValColumn').show();
				me.lookupReference('tk1FromColumn').show();
				me.lookupReference('tk1ToColumn').show();
			} else {
				me.lookupReference('tk1Range').hide();
				me.lookupReference('tk1From').hide();
				me.lookupReference('tk1To').hide();
				me.lookupReference('tk1Name').hide();
				me.lookupReference('tk1Val').hide();
				me.lookupReference('tk1ValColumn').hide();
				me.lookupReference('tk1FromColumn').hide();
				me.lookupReference('tk1ToColumn').hide();
			}
			if (trackingKeyRecord.tk2Allow == 1) {
				me.lookupReference('tk2Name').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Range').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2ValColumn').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2FromColumn').setText("FROM: " + trackingKeyRecord.tk2Name);
				me.lookupReference('tk2ToColumn').setText("TO: " + trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Range').show();
				me.lookupReference('tk2From').show();
				me.lookupReference('tk2To').show();
				me.lookupReference('tk2Name').show();
				me.lookupReference('tk2Val').show();
				me.lookupReference('tk2ValColumn').show();
				me.lookupReference('tk2FromColumn').show();
				me.lookupReference('tk2ToColumn').show();
			} else {
				me.lookupReference('tk2Range').hide();
				me.lookupReference('tk2From').hide();
				me.lookupReference('tk2To').hide();
				me.lookupReference('tk2Name').hide();
				me.lookupReference('tk2Val').hide();
				me.lookupReference('tk2ValColumn').hide();
				me.lookupReference('tk2FromColumn').hide();
				me.lookupReference('tk2ToColumn').hide();
			}
			if (trackingKeyRecord.tk3Allow == 1) {
				me.lookupReference('tk3Name').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Range').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3ValColumn').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3FromColumn').setText("FROM: " + trackingKeyRecord.tk3Name);
				me.lookupReference('tk3ToColumn').setText("TO: " + trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Range').show();
				me.lookupReference('tk3From').show();
				me.lookupReference('tk3To').show();
				me.lookupReference('tk3Name').show();
				me.lookupReference('tk3Val').show();
				me.lookupReference('tk3ValColumn').show();
				me.lookupReference('tk3FromColumn').show();
				me.lookupReference('tk3ToColumn').show();
			} else {
				me.lookupReference('tk3Range').hide();
				me.lookupReference('tk3From').hide();
				me.lookupReference('tk3To').hide();
				me.lookupReference('tk3Name').hide();
				me.lookupReference('tk3Val').hide();
				me.lookupReference('tk3ValColumn').hide();
				me.lookupReference('tk3FromColumn').hide();
				me.lookupReference('tk3ToColumn').hide();
			}
			if (trackingKeyRecord.tk4Allow == 1) {
				me.lookupReference('tk4Name').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Range').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4ValColumn').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4FromColumn').setText("FROM: " + trackingKeyRecord.tk4Name);
				me.lookupReference('tk4ToColumn').setText("TO: " + trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Range').show();
				me.lookupReference('tk4From').show();
				me.lookupReference('tk4To').show();
				me.lookupReference('tk4Name').show();
				me.lookupReference('tk4Val').show();
				me.lookupReference('tk4ValColumn').show();
				me.lookupReference('tk4FromColumn').show();
				me.lookupReference('tk4ToColumn').show();
			} else {
				me.lookupReference('tk4Range').hide();
				me.lookupReference('tk4From').hide();
				me.lookupReference('tk4To').hide();
				me.lookupReference('tk4Name').hide();
				me.lookupReference('tk4Val').hide();
				me.lookupReference('tk4ValColumn').hide();
				me.lookupReference('tk4FromColumn').hide();
				me.lookupReference('tk4ToColumn').hide();
			}
			if (trackingKeyRecord.tk5Allow == 1) {
				me.lookupReference('tk5Name').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Range').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5ValColumn').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5FromColumn').setText("FROM: " + trackingKeyRecord.tk5Name);
				me.lookupReference('tk5ToColumn').setText("TO: " + trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Range').show();
				me.lookupReference('tk5From').show();
				me.lookupReference('tk5To').show();
				me.lookupReference('tk5Name').show();
				me.lookupReference('tk5Val').show();
				me.lookupReference('tk5ValColumn').show();
				me.lookupReference('tk5FromColumn').show();
				me.lookupReference('tk5ToColumn').show();
			} else {
				me.lookupReference('tk5Range').hide();
				me.lookupReference('tk5From').hide();
				me.lookupReference('tk5To').hide();
				me.lookupReference('tk5Name').hide();
				me.lookupReference('tk5Val').hide();
				me.lookupReference('tk5ValColumn').hide();
				me.lookupReference('tk5FromColumn').hide();
				me.lookupReference('tk5ToColumn').hide();
			}
			if (trackingKeyRecord.tk6Allow == 1) {
				me.lookupReference('tk6Name').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6Range').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6ValColumn').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6FromColumn').setText("FROM: " + trackingKeyRecord.tk6Name);
				me.lookupReference('tk6ToColumn').setText("TO: " + trackingKeyRecord.tk6Name);
				me.lookupReference('tk6Range').show();
				me.lookupReference('tk6From').show();
				me.lookupReference('tk6To').show();
				me.lookupReference('tk6Name').show();
				me.lookupReference('tk6Val').show();
				me.lookupReference('tk6ValColumn').show();
				me.lookupReference('tk6FromColumn').show();
				me.lookupReference('tk6ToColumn').show();
			} else {
				me.lookupReference('tk6Range').hide();
				me.lookupReference('tk6From').hide();
				me.lookupReference('tk6To').hide();
				me.lookupReference('tk6Name').hide();
				me.lookupReference('tk6Val').hide();
				me.lookupReference('tk6ValColumn').hide();
				me.lookupReference('tk6FromColumn').hide();
				me.lookupReference('tk6ToColumn').hide();
			}
			if (trackingKeyRecord.tk7Allow == 1) {
				me.lookupReference('tk7Name').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7Range').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7ValColumn').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7FromColumn').setText("FROM: " + trackingKeyRecord.tk7Name);
				me.lookupReference('tk7ToColumn').setText("TO: " + trackingKeyRecord.tk7Name);
				me.lookupReference('tk7Range').show();
				me.lookupReference('tk7From').show();
				me.lookupReference('tk7To').show();
				me.lookupReference('tk7Name').show();
				me.lookupReference('tk7Val').show();
				me.lookupReference('tk7ValColumn').show();
				me.lookupReference('tk7FromColumn').show();
				me.lookupReference('tk7ToColumn').show();
			} else {
				me.lookupReference('tk7Range').hide();
				me.lookupReference('tk7From').hide();
				me.lookupReference('tk7To').hide();
				me.lookupReference('tk7Name').hide();
				me.lookupReference('tk7Val').hide();
				me.lookupReference('tk7ValColumn').hide();
				me.lookupReference('tk7FromColumn').hide();
				me.lookupReference('tk7ToColumn').hide();
			}
			if (trackingKeyRecord.tk8Allow == 1) {
				me.lookupReference('tk8Name').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8Range').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8ValColumn').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8FromColumn').setText("FROM: " + trackingKeyRecord.tk8Name);
				me.lookupReference('tk8ToColumn').setText("TO: " + trackingKeyRecord.tk8Name);
				me.lookupReference('tk8Range').show();
				me.lookupReference('tk8From').show();
				me.lookupReference('tk8To').show();
				me.lookupReference('tk8Name').show();
				me.lookupReference('tk8Val').show();
				me.lookupReference('tk8ValColumn').show();
				me.lookupReference('tk8FromColumn').show();
				me.lookupReference('tk8ToColumn').show();
			} else {
				me.lookupReference('tk8Range').hide();
				me.lookupReference('tk8From').hide();
				me.lookupReference('tk8To').hide();
				me.lookupReference('tk8Name').hide();
				me.lookupReference('tk8Val').hide();
				me.lookupReference('tk8ValColumn').hide();
				me.lookupReference('tk8FromColumn').hide();
				me.lookupReference('tk8ToColumn').hide();
			}
			if (trackingKeyRecord.tk9Allow == 1) {
				me.lookupReference('tk9Name').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9Range').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9ValColumn').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9FromColumn').setText("FROM: " + trackingKeyRecord.tk9Name);
				me.lookupReference('tk9ToColumn').setText("TO: " + trackingKeyRecord.tk9Name);
				me.lookupReference('tk9Range').show();
				me.lookupReference('tk9From').show();
				me.lookupReference('tk9To').show();
				me.lookupReference('tk9Name').show();
				me.lookupReference('tk9Val').show();
				me.lookupReference('tk9ValColumn').show();
				me.lookupReference('tk9FromColumn').show();
				me.lookupReference('tk9ToColumn').show();
			} else {
				me.lookupReference('tk9Range').hide();
				me.lookupReference('tk9From').hide();
				me.lookupReference('tk9To').hide();
				me.lookupReference('tk9Name').hide();
				me.lookupReference('tk9Val').hide();
				me.lookupReference('tk9ValColumn').hide();
				me.lookupReference('tk9FromColumn').hide();
				me.lookupReference('tk9ToColumn').hide();
			}
			if (trackingKeyRecord.tk10Allow == 1) {
				me.lookupReference('tk10Name').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10Range').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10ValColumn').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10FromColumn').setText("FROM: " + trackingKeyRecord.tk10Name);
				me.lookupReference('tk10ToColumn').setText("TO: " + trackingKeyRecord.tk10Name);
				me.lookupReference('tk10Range').show();
				me.lookupReference('tk10From').show();
				me.lookupReference('tk10To').show();
				me.lookupReference('tk10Name').show();
				me.lookupReference('tk10Val').show();
				me.lookupReference('tk10ValColumn').show();
				me.lookupReference('tk10FromColumn').show();
				me.lookupReference('tk10ToColumn').show();
			} else {
				me.lookupReference('tk10Range').hide();
				me.lookupReference('tk10From').hide();
				me.lookupReference('tk10To').hide();
				me.lookupReference('tk10Name').hide();
				me.lookupReference('tk10Val').hide();
				me.lookupReference('tk10ValColumn').hide();
				me.lookupReference('tk10FromColumn').hide();
				me.lookupReference('tk10ToColumn').hide();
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
		// var textTk1Val = me.lookupReference('tk1Val');
		var mapTypeCombo = me.lookupReference('cmbMapType');
		var textTk1Val = me.lookupReference('tk1Val').getValue().toString();
		var textTk2Val = me.lookupReference('tk2Val').getValue().toString();
		var textTk3Val = me.lookupReference('tk3Val').getValue().toString();
		var textTk4Val = me.lookupReference('tk4Val').getValue().toString();
		var textTk5Val = me.lookupReference('tk5Val').getValue().toString();
		var textTk6Val = me.lookupReference('tk6Val').getValue().toString();
		var textTk7Val = me.lookupReference('tk7Val').getValue().toString();
		var textTk8Val = me.lookupReference('tk8Val').getValue().toString();
		var textTk9Val = me.lookupReference('tk9Val').getValue().toString();
		var textTk10Val = me.lookupReference('tk10Val').getValue().toString();

		if (me.lookupReference('fringeRuleCombo').getRawValue().trim() == "") {
			Helper.showMessage('Error', 'Please Select Fringe Rule', null, Ext.MessageBox.ERROR);
			me.lookupReference('fringeRuleCombo').focus();
			return false;
		}

		// var regExp1 = /^[A-Za-z0-9$&#]*$/;
		var regExp1 = /((?=.*[A-Za-z0-9])(?=.*[#$]))/;
		if (mapTypeCombo.getValue() == 'Mask') {
			// if(!me.valuesContainMaskChars(textTk1Val)) {
			if ((textTk1Val.trim().length > 0) && (!regExp1.test(textTk1Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk2Val.trim().length > 0) && (!regExp1.test(textTk2Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk3Val.trim().length > 0) && (!regExp1.test(textTk3Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk4Val.trim().length > 0) && (!regExp1.test(textTk4Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk5Val.trim().length > 0) && (!regExp1.test(textTk5Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk6Val.trim().length > 0) && (!regExp1.test(textTk6Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk7Val.trim().length > 0) && (!regExp1.test(textTk7Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk8Val.trim().length > 0) && (!regExp1.test(textTk8Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk9Val.trim().length > 0) && (!regExp1.test(textTk9Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk10Val.trim().length > 0) && (!regExp1.test(textTk10Val.trim()))) {
				Helper.showMessage('Error', 'You must use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			// }
		} else {
			// if(me.valuesContainMaskChars()) {
			if ((textTk1Val.trim().length > 0) && (regExp1.test(textTk1Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk2Val.trim().length > 0) && (regExp1.test(textTk2Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk3Val.trim().length > 0) && (regExp1.test(textTk3Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk4Val.trim().length > 0) && (regExp1.test(textTk4Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk5Val.trim().length > 0) && (regExp1.test(textTk5Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk6Val.trim().length > 0) && (regExp1.test(textTk6Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk7Val.trim().length > 0) && (regExp1.test(textTk7Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk8Val.trim().length > 0) && (regExp1.test(textTk8Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk9Val.trim().length > 0) && (regExp1.test(textTk9Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			if ((textTk10Val.trim().length > 0) && (regExp1.test(textTk10Val.trim()))) {
				Helper.showMessage('Error', 'You must not use mask characters # or $ in tracking key values with mask', null, Ext.MessageBox.ERROR);
				return false;
			}
			// }
		}

		if (me.lookupReference('cmbDayKeys').getValue() != 'All') {
			if (me.lookupReference('tk1From').getValue().length < 1) {
				Helper.showMessage('Error', 'You must enter tracking key from values', null, Ext.MessageBox.ERROR);
				me.lookupReference('tk1From').focus();
				return false;
			}
			if (me.lookupReference('tk1To').getValue().length < 1) {
				Helper.showMessage('Error', 'You must enter tracking key to values', null, Ext.MessageBox.ERROR);
				me.lookupReference('tk1To').focus();
				return false;
			}
		}
		return true;
	},

	valuesContainMaskChars : function() {
		var me = this;
		// var regExp = "/^\d{5}$/";
		var regExp1 = /^[0-9#$]*$/; // /^[a-z0-9_\$\-#\+]/i;
		var textTk1Val = me.lookupReference('tk1Val').getValue().toString();
		// if ((textTk1Val.trim().length > 0) && (regExp1.test(textTk1Val.trim())) ) {
		if ((textTk1Val.trim().length > 0) && ((textTk1Val.indexOf("#") != -1) || (textTk1Val.indexOf("$") != -1))) {
			// textTk1Val.focus();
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

		if (me.currentForm.isValid() && me.isValidFringeMap()) {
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
		var me = this;
		if (me.lookupReference('fringeRuleCombo').getRawValue().trim() == "") {
			var gridStore = me.lookupReference('clientFringeMappingGrid').getStore();
			gridStore.removeAll();
		} else {
			me.reloadGrid(me.lookupReference('clientFringeMappingGrid'), me.lookupReference('clientFringeMappingForm'));
		}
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
