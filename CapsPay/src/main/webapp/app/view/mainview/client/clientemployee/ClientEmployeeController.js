/**
 * view controller of ClientEmployee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployeeController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientemployee-viewctrl',
	isSsnChanged : false,
	sscn : '',
	unmaskedsscn: '',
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
		//formFieldValues.ssn=me.encryptData(formFieldValues.ssn);
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.clientEmployeeValid()) {
			if(me.isSsnChanged && me.currentGrid!==undefined && me.currentGrid.getSelection()!==undefined && me.currentGrid.getSelection().length>0){
				formFieldValues.sscn =me.encryptData(me.currentGrid.getSelection()[0].data.tempSsn);
			}else{
				formFieldValues.sscn = me.sscn;
			}
			if (formFieldValues.clientEmployeeId != null && formFieldValues.clientEmployeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	clientEmployeeValid : function() {
		var me = this;
		 var txtSsn = me.lookupReference('txtSsn');
		 var ssn = txtSsn.getValue();
		// Mixin - function to save the form/update the record
		if(me.isSsnChanged){
			ssn=me.encryptData(me.currentGrid.getSelection()[0].data.tempSsn);
			//me.lookupReference('txtSsn').setValue(formFieldValues.ssn);
		}else{
			ssn=me.sscn;
		}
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
			selectedRecord.data.tempSsn=selectedRecord.data.sscn;
			selectedRecord.data.sscn=selectedRecord.data.maskedSsn;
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
		me.unmaskedsscn='';
		var eorEmployeeBn = Ext.ComponentQuery.query('button[text="EOR-Emp"]', me.getView())[0];
		eorEmployeeBn.disable();
		me.resetFormFields(me.lookupReference('clientEmployeeForm'));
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
	maskSscn: function (sscn) {
		const me=this;
		return 'XXX-XX-'+me.decrypt(sscn).substring(5,9);
	},
	onSsnKeyUp : function (txtSsn,cmp,eOpts) {
		const me=this;
		if(cmp.length==1){
			me.unmaskedsscn=me.unmaskedsscn+cmp;
		}
		else if(cmp.length==4){
			me.unmaskedsscn=me.unmaskedsscn.substring(0,5)+cmp;
		}else if(cmp.length>1 && cmp.length<=5){
			me.unmaskedsscn=me.unmaskedsscn+cmp.substring(cmp.length-1);
		}
		else if(cmp==='' && txtSsn.actualValue.length===1 && me.lookupReference('txtSsn').getValue()!=''){
			me.unmaskedsscn=me.unmaskedsscn+txtSsn.actualValue;
		}else if((txtSsn.rawValue===''||txtSsn.rawValue.length==0) && me.lookupReference('txtSsn').getValue()===''){
			me.unmaskedsscn='';
		}
		if(txtSsn.rawValue.length==3 || txtSsn.rawValue.length==6){
			me.lookupReference('txtSsn').setValue(txtSsn.rawValue+'-');
			me.isSsnChanged = false;
		}
		me.currentGrid=me.lookupReference('clientEmployeeGrid');
		if(me.currentGrid!=undefined && me.currentGrid.getSelection()!==undefined && me.currentGrid.getSelection().length>0){
			if(txtSsn.rawValue==me.currentGrid.getSelection()[0].data.maskedSsn){
				me.isSsnChanged = true;
			}
		}else{
			me.isSsnChanged = false;
		}
		txtSsn.rawValue = txtSsn.rawValue.replaceAll("-", "");
		var ssn=''
		if(me.currentGrid!=undefined && me.currentGrid.getSelection()!==undefined && me.currentGrid.getSelection().length>0){
			if(me.currentGrid.getSelection()[0].data.tempSsn!=undefined && me.currentGrid.getSelection()[0].data.tempSsn!=''){
				ssn=me.encryptData(me.currentGrid.getSelection()[0].data.tempSsn);
			}else{
				ssn=me.encryptData(me.currentGrid.getSelection()[0].data.sscn);
			}
		}
		for(var i=0;i<ssn.length;i++){
			if(txtSsn.rawValue.charAt(i)=='X'){
				txtSsn.rawValue=txtSsn.rawValue.substring(0,i)+ssn.charAt(i)+txtSsn.rawValue.substring(i+1);
				me.isSsnChanged = false;
				//break;
			}
		}
		if(ssn='' || ssn==undefined || ssn.length==0){
			me.isSsnChanged = true;
		}
		if(me.unmaskedsscn.length==9){
			me.isSsnChanged = false;
			me.sscn=me.unmaskedsscn;
		}else{
			me.sscn=txtSsn.rawValue;
		}
	},

	onSpecialKey : function (txtSsn, e) {
		const me=this;
		if (e.getKey() == e.BACKSPACE || e.getKey() == e.DELETE) {
			me.unmaskedsscn=me.unmaskedsscn.substring(0,me.unmaskedsscn.length-1);
			console.log(me.unmaskedsscn);
		}
	}

});
