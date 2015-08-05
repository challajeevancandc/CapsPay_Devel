/*
 * Batch - Timecard Popup Window viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.mainview.batch.timecards.PopupWinController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-popupwin-viewctrl',
	
	/*Timecard Notes section*/
	onRefreshNoteBtnClick : function(btn) {
		this.lookupReference('timecardNoteForm').reset();
		this.getStore('timecardNoteList').load();
	},
	onAddNoteBtnClick : function(btn) {
		alert('onEorEmployeeMatchBtnClick');
	},
	/*End of Timecard Notes section*/
	
	/* Move Timecard Section*/
	onMoveBtnClick : function(btn) {
		//Add code here for move time card
	},
	onCancelBtnClick : function(btn) {
		this.getView().destroy();
	},
	/* End of Move Timecard Section*/
	
	/* Change location Timecard Section*/
	onChangeLocationBtnClick : function(btn) {
		//Add code here for change location timecard
	},
	
	/* End of Change location Timecard Section*/
	
	/*Timecard EorEmployee Match Section*/
	onEorEmployeeRefreshBtnClick : function(btn) {
		var isChecked = false;
		if (this.lookupReference('cbFirstName').getValue()) {
			isChecked = this.isValidValue('tfFirstName',
					"First Name", btn);
		}
		if (this.lookupReference('cbLastName').getValue()) {
			isChecked = this.isValidValue('tfLastName',
					"Last Name", btn);
		}
		if (this.lookupReference('cbSsn').getValue()) {
			isChecked = this.isValidValue('tfSsn', "SSN", btn);
		}
		if (isChecked) {
			this.lookupReference('eorEmployeeDetail').reset();
			this.getStore('possibleEorEmployeeMatchList')
					.load();
		} else if (isChecked == undefined) {
			return;
		} else {
			Helper
					.showMsg(
							"Information",
							"At least one parameter must be selected and its value cannot be blank.",
							btn, Ext.MessageBox.INFO);
		}
	},
	isValidValue : function(referenceName, fieldName, btn) {
		var isChecked = false;
		if (this.lookupReference(referenceName).getValue()
				.trim() != '') {
			isChecked = true;
			return isChecked;
		} else {
			Helper.showMsg("Information", fieldName
					+ " cannot be blank if selected", btn,
					Ext.MessageBox.INFO);
			return;
		}

	},
	onEorEmployeeMatchBtnClick : function(btn) {
		alert('onEorEmployeeMatchBtnClick');
	},
	onEmployeeWithNoEorEmployeeSelection : function(view,
			selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			this.getStore('possibleEorEmployeeMatchList')
					.load();
		}
	},
	onPossibleEorEmployeeSelection : function(view,
			selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			this.lookupReference('eorEmployeeDetail')
					.loadRecord(selectedRecord);
		}
	}
	/*End of Eor Employee Match Section*/
});
