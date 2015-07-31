/*
 * Batch - Eor Employee Match Window viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.batch.timecards.EorEmployeeMatchWinController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-employeematchwin-viewctrl',
	onRefreshButtonClick:function(btn){
		var isChecked = false;
		if(this.lookupReference('cbFirstName').getValue()){
			isChecked=this.isValidValue('tfFirstName',"First Name",btn);
		}
		if(this.lookupReference('cbLastName').getValue()){
			isChecked=this.isValidValue('tfLastName',"Last Name",btn);
		}
		if(this.lookupReference('cbSsn').getValue()){
			isChecked=this.isValidValue('tfSsn',"SSN",btn);
		}
		if(isChecked){
			this.lookupReference('eorEmployeeDetail').reset();
			this.getStore('possibleEorEmployeeMatchList').load();
		}
		else if(isChecked == undefined){
			return;
		}
		else{
			Helper.showMsg("Information","At least one parameter must be selected and its value cannot be blank.",btn,Ext.MessageBox.INFO);
		}
	},
	isValidValue : function(referenceName,fieldName,btn){
		var isChecked = false ;
		if(this.lookupReference(referenceName).getValue().trim() != ''){
			 isChecked = true;
			 return isChecked;
		}
		else{
			Helper.showMsg("Information",fieldName +" cannot be blank if selected",btn,Ext.MessageBox.INFO);
			return ;
		}
		
	},
	onEorEmployeeMatchBtnClick:function(btn){
		alert('onEorEmployeeMatchBtnClick');
	},
	onEmployeeWithNoEorEmployeeSelection:function(view, selectedRecord, item, index, event){
		if (selectedRecord != undefined) {
			this.getStore('possibleEorEmployeeMatchList').load();
		}
	},
	onPossibleEorEmployeeSelection:function(view, selectedRecord, item, index, event){
		if (selectedRecord != undefined) {
			this.lookupReference('eorEmployeeDetail').loadRecord(selectedRecord);
		}
	}
});
