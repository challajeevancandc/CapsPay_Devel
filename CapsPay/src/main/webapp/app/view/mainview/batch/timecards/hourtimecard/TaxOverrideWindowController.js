	
	Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowController',{
		extend : 'Ext.app.ViewController',	
		alias : 'controller.batch-taxOverridewindow-viewctrl',	
		recquires : ['CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindow','CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController'],
	timeacardHeaderId : null,
	netAmount : 0,
	newNetAmount : 0,
	isNetAmountChanged : false,
	batchStatus : null,
	
	loadGridData : function(timecardHeaderId,batchStatus){
	 	var me  = this;
	 	me.timecardHeaderId = timecardHeaderId;
		 me.batchStatus = batchStatus;
		var paramsObject = {
			timecardHeaderId : me.timecardHeaderId
		};
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'hourTimecardController/getTaxTypeList', 
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
			    try {
				    var record = Ext.util.JSON.decode(response.responseText);
					var taxOverrideGrid = Ext.ComponentQuery.query('#taxOverrideWindowGrid')[0];
					var taxOverrideGridStore = taxOverrideGrid.getStore();
					taxOverrideGridStore.loadData(record);
					me.netAmount = record[0].netAmount;	
					me.lookupReference('netAmount').setValue(record[0].netAmount);
					me.batchStatus = record[0].isErrored == 1 ? "Errored" : me.batchStatus ;
				} catch (ex) {
					// Hide the progress bar upon success of operation
					    Ext.MessageBox.hide();
						var message = ex.message;
						Ext.Msg.alert('Status', 'Exception: ' + message);
					
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
		    }
		});
	},
		
	onClearBtnClick : function (){
		var me = this;
		var taxOverrideAmountOnClear = null;
		var gridStore = me.lookupReference('taxOverrideWindowGrid').getStore().data;
		for (var i = 0; i < gridStore.length; i++) {
			if (gridStore.getAt(i).data.taxOverrideAmount != null) {
				taxOverrideAmountOnClear = (me.batchStatus != "Open" && me.batchStatus!= "Approved" && me.batchStatus != "Errored") ? taxOverrideAmountOnClear + gridStore.getAt(i).data.taxOverrideAmount : null;
				gridStore.getAt(i).set('taxOverrideAmount', null);
			}
		}
		if (me.batchStatus != "Open" && me.batchStatus!= "Approved" && me.batchStatus != "Errored" ){
			if (!me.isNetAmountChanged) {
				me.newNetAmount = me.netAmount + taxOverrideAmountOnClear;
				me.isNetAmountChanged = true;
			} else {
				me.newNetAmount = me.newNetAmount + taxOverrideAmountOnClear;
			}
			me.lookupReference('netAmount').setValue(me.newNetAmount);
		}
	},
		
	  onRefreshBtnClick : function(){
		   var me  = this;
			var paramsObject = {
				timecardHeaderId : me.timecardHeaderId
			};	
			Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'hourTimecardController/getTaxTypeList', 
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
				success : function(response) {
				    try {
					    var record = Ext.util.JSON.decode(response.responseText);
					    var taxOverrideGrid = Ext.ComponentQuery.query('#taxOverrideWindowGrid')[0];
						var taxOverrideGridStore = taxOverrideGrid.getStore();
						taxOverrideGridStore.loadData(record);
						me.lookupReference('netAmount').setValue(record[0].netAmount);
						me.isNetAmountChanged = false;
						me.netAmount = record[0].netAmount;
						me.newNetAmount = 0;
					} catch (ex) {
					// Hide the progress bar upon success of operation
					    Ext.MessageBox.hide();
						var message = ex.message;
						Ext.Msg.alert('Status', 'Exception: ' + message);
					}
			    },
				failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			    }
		});
	},
	    onSaveBtnClick : function(selectedRecord){
			var me =  this;
			var listSelectedData = [];		
			var gridData = me.lookupReference('taxOverrideWindowGrid').getStore().getModifiedRecords();
			for(var i=0;i<gridData.length;i++){
				if(gridData[i].data.tcTaxOverrideId != 0){
						var selectedData = {};
						selectedData.timecardHeaderId = gridData[i].data.timecardHeaderId;
						selectedData.tcTaxOverrideId = gridData[i].data.tcTaxOverrideId;
						selectedData.taxTypeId = gridData[i].data.taxTypeId;
						selectedData.taxOverrideAmount = gridData[i].data.taxOverrideAmount;
						selectedData.updateUser = Helper.getLoginUserId();
						selectedData.gtnTaxAmount =  gridData[i].data.gtnTaxAmount;
					    selectedData.netAmount =  me.isNetAmountChanged ? me.newNetAmount : me.netAmount;
						selectedData.paySheetId = gridData[i].data.paySheetId;
				        listSelectedData.push(selectedData);
				}else{
				    if(gridData[i].data.taxOverrideAmount !=null){
						var selectedData = {};
						selectedData.timecardHeaderId = gridData[i].data.timecardHeaderId;
						selectedData.tcTaxOverrideId = gridData[i].data.tcTaxOverrideId;
						selectedData.taxTypeId = gridData[i].data.taxTypeId;
						selectedData.taxOverrideAmount = gridData[i].data.taxOverrideAmount;
						selectedData.gtnTaxAmount =  gridData[i].data.gtnTaxAmount;
						selectedData.updateUser = Helper.getLoginUserId();
						selectedData.netAmount =  me.isNetAmountChanged ? me.newNetAmount : me.netAmount;
						selectedData.paySheetId = gridData[i].data.paySheetId;
						listSelectedData.push(selectedData);	
				}
				}
			
								
			}
			if(listSelectedData.length !=0 ){
			Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url :'hourTimecardController/saveOrUpdateTaxOverrideAmount',
				timeout : 360000,
				method : 'POST',
				jsonData : listSelectedData ,
				success : function(response){
					try{		
            	       	me.onRefreshBtnClick();
					}catch(ex){
						var message = ex.message;
						Ext.Msg.alert('Status', 'Exception: ' + message);
					}
				},
				failure : function(response){
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					}
				}
		    });
			}
		},
	onAmountChange : function(field, newVal, oldVal){
		var me = this;
		if(me.batchStatus != "Open" && me.batchStatus!= "Approved" && me.batchStatus != "Errored" ) {
			var dif = (newVal == null ? 0 : newVal) - (oldVal == null ? 0 : oldVal);
			if (!me.isNetAmountChanged) {
				me.newNetAmount = me.netAmount - dif;
				me.isNetAmountChanged = true ;
			} else {
				me.newNetAmount = me.newNetAmount - dif;
			}
			me.lookupReference('netAmount').setValue(me.newNetAmount);
		}
	},
		beforeClose : function(panel, eOpts){
			var me = this;
		//var gridStore =	me.lookupReference('taxOverrideWindowGrid').getStore();
			me.lookupReference('taxOverrideWindowGrid').getStore().getData().removeAll();
	}
});
