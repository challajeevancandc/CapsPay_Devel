/**
 * view controller of ClientEmployee view
 *
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployeeController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientemployee-viewctrl',
	tempSsn:'',
	originalSsn:'',
	cursorPosition:-1,
	originalAmEmployeeNumber:'',
	amSsnCursorPosition:-1,
    isregexFlag:false,
	isSsnValid: false,
	pastedData: '',
	pastedData1: '',
	populateClientEmployeeListBasedUponClient : function(component, eOpts) {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var eorEmployeeBn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		var clientEmployeeListStore = me.getStore('clientEmployeeList');
		for(var i=0;i<clientEmployeeListStore.getCount();i++){
			var record = clientEmployeeListStore.getAt(i);
			record.set('sscn', me.decrypt(record.get('ssn')));
		}
		// load cost group combo based on eor selection header combo
		if (clientCmb.getValue()) {
			clientEmployeeListStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'lastName' : component.searchText
			});
			clientEmployeeListStore.load();
		}
		eorEmployeeBn.disable();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var eorEmployeeBn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.resetFormFields(me.lookupReference('clientEmployeeForm'));
		me.lookupReference('clientEmployeeGrid').getStore().clearFilter();
		var clientEmployeeListStore = me.getStore('clientEmployeeList');
		for(var i=0;i<clientEmployeeListStore.getCount();i++){
			var record = clientEmployeeListStore.getAt(i);
			record.set('sscn', me.decrypt(record.get('ssn')));
		}
		clientEmployeeListStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue()
		});
		clientEmployeeListStore.loadPage(1);
		me.clearSsn();
		eorEmployeeBn.disable();
	},
	// Save Button
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientEmployeeForm');
		me.currentGrid = me.lookupReference('clientEmployeeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		// Need to be Changed
		var txtSsn = me.lookupReference('txtSsn').getValue();
		var txtSsn1 = txtSsn.replace("-", "");
		formFieldValues.ssn = txtSsn1.replace("-", "");
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.clientEmployeeValid()) {
			formFieldValues.sscn = me.encryptData(me.pastedData!=null && me.pastedData.length==9?me.pastedData: me.originalSsn);
			formFieldValues.ssn='';
			if(formFieldValues.amEmployeeNumber!=null && formFieldValues.amEmployeeNumber!=''){
				formFieldValues.amEmployeeNumber=me.encryptData(me.pastedData1!=null && me.pastedData1.length==9?me.pastedData1: me.originalAmEmployeeNumber);
			}else if(formFieldValues.amEmployeeNumber==null || formFieldValues.amEmployeeNumber==''){
				formFieldValues.amEmployeeNumber='';
			}
			if (formFieldValues.clientEmployeeId != null && formFieldValues.clientEmployeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				me.clearFields();
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				me.clearFields();
			}

		}
	},
	clientEmployeeValid: function () {
		var me = this;
		var txtSsn = me.lookupReference('txtSsn');
		var ssn = me.pastedData!=null && me.pastedData.length==9?me.pastedData: me.originalSsn;
		ssn = ssn.replace(/-/g, "");
		var regExp = /^\d{9}$/;
		if (!regExp.test(ssn)) {
			Helper.showMessage('Error', "You must enter a 9-digit SSN", null, Ext.MessageBox.INFO);
			txtSsn.focus();
			return false;
		}
		return true;
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		var eorEmployeeBn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		var currentForm = me.lookupReference('clientEmployeeForm');
		if (selectedRecord != undefined) {
			eorEmployeeBn.enable();
			me.originalSsn='';
			me.originalAmEmployeeNumber='';
			if(me.originalSsn==''){
				if(selectedRecord.data.sscn!=undefined && selectedRecord.data.sscn!='' && selectedRecord.data.sscn.includes('X')){
					selectedRecord.data.originalSsn=me.decrypt(selectedRecord.data.tempSsn);
				}else{
					selectedRecord.data.originalSsn=/^\d+$/.test(selectedRecord.data.sscn)?selectedRecord.data.sscn: me.decrypt(selectedRecord.data.sscn);
				}
				me.originalSsn=selectedRecord.data.originalSsn;
			}
			if(me.originalAmEmployeeNumber==''){
				if(selectedRecord.data.amEmployeeNumber!=undefined && selectedRecord.data.amEmployeeNumber!='' && selectedRecord.data.amEmployeeNumber.includes('X')){
					selectedRecord.data.originalAmEmployeeNumber=me.decrypt(selectedRecord.data.tempAmEmployeeNumber);
				}else{
					selectedRecord.data.originalAmEmployeeNumber=/^\d+$/.test(selectedRecord.data.amEmployeeNumber)?selectedRecord.data.amEmployeeNumber: me.decrypt(selectedRecord.data.amEmployeeNumber);
				}
				me.originalAmEmployeeNumber=selectedRecord.data.originalAmEmployeeNumber;
			}
			if(selectedRecord.data.sscn!=undefined && selectedRecord.data.sscn!='' && selectedRecord.data.sscn.includes('X')){
				selectedRecord.data.sscn=selectedRecord.data.maskedSsn;
			}else{
				selectedRecord.data.tempSsn=selectedRecord.data.sscn;
				selectedRecord.data.sscn=selectedRecord.data.maskedSsn;
			}

			if(selectedRecord.data.amEmployeeNumber === undefined || selectedRecord.data.amEmployeeNumber ==='' || !selectedRecord.data.amEmployeeNumber.includes('X')){
				selectedRecord.data.tempAmEmployeeNumber=selectedRecord.data.amEmployeeNumber;
			}
			selectedRecord.data.amEmployeeNumber=selectedRecord.data.maskedAmEmployeeNumber.length==11 ?selectedRecord.data.maskedAmEmployeeNumber :"";
			currentForm.loadRecord(selectedRecord);
		} else {
			eorEmployeeBn.disable();
		}
		// calling this mixin function to enable the toolbar
		// buttons like save/delete/duplicate
		me.enableButtonsOnRecordSelection(currentForm);
	},
	onClearBtnClick : function(btn) {
		var me = this;
		var eorEmployeeBn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		eorEmployeeBn.disable();
		me.resetFormFields(me.lookupReference('clientEmployeeForm'));
		me.clearSsn();
	},

	// EOR - Employee Button
	onEOREmpBtnClick : function(btn) {
		var me = this;
		var eorEmployeeId = me.lookupReference('clientEmployeeGrid').getSelectionModel().getSelection()[0].data.eorEmployeeId;
		var ssn = me.lookupReference('txtSsn').getValue();
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		if (eorEmployeeId && eorEmployeeId != 0) {
			// get the tabitem and remove it from tabpanel after eor change
			var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
			if (employeeTab != undefined) {
				tabPanel.remove(employeeTab);
			}
			// To opens Eor Employee screen
			Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false, eorEmployeeId);
			var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
			var employeeInquiryViewController = employeeInquiryView.getController();
			employeeInquiryViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
			employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
			employeeInquiryViewController.loadEorEmployeeData();
			employeeInquiryViewController.loadEorEmployeeDataNoteTabList();
			employeeInquiryViewController.lookupReference('empSearchCombo').setValue('SSN');
			employeeInquiryViewController.lookupReference('txtSSN').focus();
		} else {
			Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSsn').getValue() + '.', null, Ext.MessageBox.ERROR);
		}
	},


	encryptData : function(str) {
		if (!str) str = "";
		str = (str == "undefined" || str == "null") ? "" : str;
		try {
			var key = 146;
			var pos = 0;
			ostr = '';
			while (pos < str.length) {
				ostr = ostr + String.fromCharCode(str.charCodeAt(pos) ^ key);
				pos += 1;
			}

			return ostr;
		} catch (ex) {
			return '';
		}
	},

	decrypt: function (str) {
		if (!str) str = "";
		str = (str == "undefined" || str == "null") ? "" : str;
		try {
			var key = 146;
			var pos = 0;
			ostr = '';
			while (pos < str.length) {
				ostr = ostr + String.fromCharCode(key ^ str.charCodeAt(pos));
				pos += 1;
			}

			return ostr;
		} catch (ex) {
			return '';
		}
	},
	onSsnKeyUp : function (field, newValue, oldValue) {
		const me=this;
		var myString = field.rawValue.substring(0, 8).replaceAll('-', '');
		var regex = /X(\d+)X/g;
		var match = regex.exec(myString);
		console.log("rawValue",field.rawValue);
	    if (match) {
			var number = match[1];
			var index = match.index + 1;
			me.originalSsn=me.originalSsn.slice(0, index) + number+me.originalSsn.slice(index+1);
			me.isregexFlag=true;
		}else if(match==null && /^\d/.test(myString.at(0))){
			me.originalSsn=myString.at(0)+me.originalSsn.slice(1);
			me.isregexFlag=true;
		}else if (match==null && myString=="" && field.rawValue.length==0){
			me.originalSsn="";
			me.isregexFlag=false;
		}
		else{
			me.isregexFlag=false;
		}
		if (field.rawValue.length == 3 || field.rawValue.length == 6) {
			me.lookupReference('txtSsn').setValue(field.rawValue + '-');
		}
		if(field.rawValue.length==11 && !field.rawValue.includes("X")){
			me.pastedData= field.rawValue.replaceAll('-', '');
			console.log("pastedData",me.pastedData,field.rawValue.replaceAll('-', ''));
		}
	},

	onSpecialKey : function (txtSsn, e) {
		const me=this;
		if (e.getKey() == e.BACKSPACE) {
			me.cursorPosition= Math.max(me.cursorPosition - 1, 0);
		} else if (e.getKey() == e.DELETE) {
			return me.cursorPosition;
		}
	},
	keyup: function(field) {
		var me=this;
		var index=me.getDeletedIndex(field);
		field.originalValue = field.getValue().replace(/\D/g, ''); // Update original SSN on keyup
		 if(!me.isregexFlag && field.originalValue!='' && field.originalValue.length==4){
			me.originalSsn=me.originalSsn.substring(0,5)+field.originalValue;
		}
		 else if(!me.isregexFlag && field.actualValue!='' && field.rawValue.length<=7){
			 if(me.cursorPosition==4 || me.cursorPosition==5){
				 me.cursorPosition=me.cursorPosition-1;
			 }else if(me.cursorPosition==7){
				 me.cursorPosition=me.cursorPosition-2;
			 }
			 me.originalSsn=me.originalSsn.slice(0, me.cursorPosition-1) + field.actualValue.slice(-1)+me.originalSsn.slice(me.cursorPosition);
			 if(field.rawValue.length==11){
				 field.setRawValue(field.rawValue.replace(field.rawValue.at(7),me.originalSsn.at(5)));
			 }
		}
	},
	getCursorPosition: function (event) {
		var me = this;
		var el=event.inputEl.el.dom;
		return el.selectionStart || 0;
	},

    // Function to get the index of the character being deleted
	getDeletedIndex:function (event) {
		var me=this;
		me.cursorPosition = me.getCursorPosition(event);
		return -1; // Not a delete action
	},
	amSsnChange : function (field, newValue, oldValue) {
		const me=this;
		var myString = field.rawValue.substring(0, 8).replaceAll('-', '');
		var regex = /X(\d+)X/g;
		var match = regex.exec(myString);
		if (match) {
			var number = match[1];
			var index = match.index + 1;
			me.originalAmEmployeeNumber=me.originalAmEmployeeNumber.slice(0, index) + number+me.originalAmEmployeeNumber.slice(index+1);
			me.isSsnValid=true;
		}else if(match==null && /^\d/.test(myString.at(0))){
			me.originalAmEmployeeNumber=myString.at(0)+me.originalAmEmployeeNumber.slice(1);
			me.isSsnValid=true;
		}else{
			me.isSsnValid=false;
		}
		if (field.rawValue.length == 3 || field.rawValue.length == 6) {
			me.lookupReference('amEmployeeNumber').setValue(field.rawValue + '-');
		}
		if(field.rawValue.length==11 && !field.rawValue.includes("X")){
			me.pastedData1= field.rawValue.replaceAll('-', '');
		}
	},

	amSsnSpecialKey : function (txtSsn, e) {
		const me=this;
		if (e.getKey() == e.BACKSPACE) {
			me.amSsnCursorPosition= Math.max(me.amSsnCursorPosition - 1, 0);
		} else if (e.getKey() == e.DELETE) {
			return me.amSsnCursorPosition;
		}
	},
	amSsnKeyup: function(field) {
		var me=this;
		me.getDeletedIndex1(field);
		field.originalValue = field.getValue().replace(/\D/g, ''); // Update original SSN on keyup
		if(!me.isSsnValid && field.originalValue!='' && field.originalValue.length==4){
			me.originalAmEmployeeNumber=me.originalAmEmployeeNumber.substring(0,5)+field.originalValue;
		}
		else if(!me.isSsnValid && field.actualValue!='' && field.rawValue.length<=7){
			if(me.amSsnCursorPosition==4 || me.amSsnCursorPosition==5){
				me.amSsnCursorPosition=me.amSsnCursorPosition-1;
			}else if(me.amSsnCursorPosition==7){
				me.amSsnCursorPosition=me.amSsnCursorPosition-2;
			}
			me.originalAmEmployeeNumber=me.originalAmEmployeeNumber.slice(0, me.amSsnCursorPosition-1) + field.actualValue.slice(-1)+me.originalAmEmployeeNumber.slice(me.amSsnCursorPosition);
		}
	},
	getDeletedIndex1:function (event) {
		var me=this;
		me.amSsnCursorPosition = me.getCursorPosition(event);
		return -1; // Not a delete action
	},
	clearFields:function(){
		var me=this;
		setTimeout(function() {
			me.clearSsn();
		}, 2000);
	},

	clearSsn:function(){
		var me=this;
		me.currentForm = me.lookupReference('clientEmployeeForm');
			var ssnField = me.currentForm.form.findField('sscn');
			var amEmployeeNumber=me.currentForm.form.findField('amEmployeeNumber');

			if (ssnField) {
				// Reset the field
				ssnField.reset();
				// Optionally clear value explicitly if needed
				ssnField.setValue('');
			}
			if(amEmployeeNumber){
				amEmployeeNumber.reset();
				amEmployeeNumber.setValue('');
			}
			me.pastedData='';
			me.pastedData1='';
	},

	onDeleteBtnClick: function(btn){
		var me = this;
		me.currentForm = me.lookupReference('clientEmployeeForm');
		me.currentGrid = me.lookupReference('clientEmployeeGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.deleted=1;
		try {Ext.Msg.show({
			title : 'Delete Record',
			message : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			fn : function(btn) {
				if (btn === 'yes') {
					Helper.showProgressWin('Updating, please wait...');
					me.deleteRecords(selectedRecord);
				}else{
					return;
				}
			}
		});
		} catch (ex) {
			Ext.MessageBox.hide();
			Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
		}
	},
	deleteRecords :  function(formFieldValues) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'clientEmployeeController/saveOrUpdateClientEmployee',//service
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				Ext.Msg.alert('Success', "Record Deleted Successfully");
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
});
