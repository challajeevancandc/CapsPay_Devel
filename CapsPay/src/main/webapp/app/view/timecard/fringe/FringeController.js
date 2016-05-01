/**
 * Timecard Fringe view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.fringe.FringeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-fringe-viewctrl',
	timecardHeaderId : null,
	isShowEmployeeFringes : 0,
	modifiedRecords : [],
	
	onFringeViewRender : function() {
		var me = this;
		if(Permission.isUserPermitable("EditFringe") || Permission.getIsMasterAdmin()) {
			me.lookupReference('fringeEditBtn').show();
		}
	},
	
	onFringeCloseBtnClick : function(btn) {
		// Destroy fringe view
		var me = this;
		me.getView().destroy();
	},
	onFringeDaysBtnClick : function(btn) {
		var me = this;
		if(me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : "Warning",
				msg : "You have unsaved changes. Click 'Yes' to proceed or 'No' to return to save changes.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn){
					if(btn == "yes") {
						me.reconfigureFringeGrid(false);
						me.getFringeList(1);
					}
				}

			});
		} else {
			me.reconfigureFringeGrid(false);
			me.getFringeList(1);
		}
	},
	onFringeSummedBtnClick : function(btn) {
		var me = this;
		if(me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : "Warning",
				msg : "You have unsaved changes. Click 'Yes' to proceed or 'No' to return to save changes.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn){
					if(btn == "yes") {
						me.reconfigureFringeGrid(false);
						me.getFringeList(0);
					}
				}

			});
		} else {
			me.reconfigureFringeGrid(false);
			me.getFringeList(0);
		}
	},
	getFringeList : function(isDays) {
		var me = this;
		if(me.timecardHeaderId != null && me.timecardHeaderId >= 0) {
			var extraParams = {
					'timecardHeaderId' : me.timecardHeaderId ,
					'isShowFringesByDay' : isDays,
					'isShowEmployeeFringes' : me.isShowEmployeeFringes
			};
			var fringeListStore = me.getStore('timecardFringeList');
			fringeListStore.getProxy().setExtraParams(extraParams);
			fringeListStore.load();
		}
	},
	onFringeEditBtnClick : function(btn, pressed, eOpts) {
		var me = this;
		var noOfModifiedRecords = me.lookupReference('timecardFringeGrid').getStore().getModifiedRecords();
		if(pressed) {
			btn.setText("Save Edit");
			me.reconfigureFringeGrid(true);
		} else {
			btn.setText("Edit");
			if(noOfModifiedRecords.length == 0) {
				Helper.showMessage("Info", "No Fringes have been changed.", null, Ext.MessageBox.INFO);
				return;
			} else {
				for(var i = 0 ; i < noOfModifiedRecords.length; i++) {
					noOfModifiedRecords[i].set('updateUser', Helper.getLoginUserId());
					//noOfModifiedRecords[i].commit();
					me.modifiedRecords.push(noOfModifiedRecords[i].getData());
				}
				me.saveFringeData(me.modifiedRecords);
				//me.reconfigureFringeGrid(false);
			}
		}
	},
	
	saveFringeData : function(modifiedRecords) {
		//write code here to save the fringe data
		var me = this;
		Ext.Ajax.request({
			url : 'fringeController/saveOrUpdateFringes',
			timeout: 120000, //120 seconds
			method : 'POST',
			jsonData : modifiedRecords,
			success : function(response) {
				try {
					me.modifiedRecords = [];
					me.lookupReference('timecardFringeGrid').getStore().removeAll();
					me.getFringeList(1);
					/*var records = Ext.decode(response.responseText);
					if(records.length > 0) {
						me.lookupReference('timecardFringeGrid').getStore().loadData(records);
					}*/
					
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	reconfigureFringeGrid : function(isEdit) {
		var me = this;
		var fringeGrid = me.lookupReference('timecardFringeGrid');
		var fringeColumns = {};
		if(isEdit) {
			fringeGrid.on("edit",function(editor , e) {
				if(e.field == "fringeRate") {
					var newValue = me.getFloatValue(e.value).toFixed(6);
					var oldValue = me.getFloatValue(e.originalValue ).toFixed(6);
					if(newValue == oldValue) {
						return ;
					}
					var totalAmount = (newValue*me.getFloatValue(e.record.get('fringeQuantity')).toFixed(4));
					e.record.set("fringeAmount", me.getFloatValue(totalAmount).toFixed(2));
					e.record.set("fringeRate", me.getFloatValue(newValue));
				} else if(e.field == "calculatedBy") {
					var newValue = e.value;
					var oldValue = e.originalValue;
					if(newValue == oldValue) {
						return ; // no changes
					}
					e.record.set("calculatedBy", newValue);
				} else if(e.field == "fringeQuantity") {
					var newValue = me.getFloatValue(e.value).toFixed(4);
					var oldValue = me.getFloatValue(e.originalValue ).toFixed(4);
					if(newValue == oldValue) {
						return ; // no changes
					}
					var totalAmount = (newValue*me.getFloatValue(e.record.get('fringeRate')).toFixed(2));
					e.record.set("fringeAmount", me.getFloatValue(totalAmount).toFixed(2));
					e.record.set("fringeQuantity", me.getFloatValue(newValue).toFixed(4));
				} else if(e.field == "fringeAmount") {
					var newValue = me.getFloatValue(e.value).toFixed(2);
					var oldValue = me.getFloatValue(e.originalValue ).toFixed(2);
					if(newValue == oldValue) {
						return ; // no changes
					}
					var totalAmount = (newValue/me.getFloatValue(e.record.get('fringeRate')).toFixed(2));
					e.record.set("fringeQuantity", me.getFloatValue(totalAmount).toFixed(2));
					e.record.set("fringeAmount", me.getFloatValue(newValue).toFixed(2));
				}
			});
			fringeColumns = [ {
				xtype : 'rownumberer',
				width : 40,
				resizable : true
			}, {
				text : 'Timecard Fring Id',
				dataIndex : 'timecardFringeId',
				hidden : true,
				minWidth : 150,
				flex : 1
			}, {
				text : 'Contract / Union',
				dataIndex : 'fringeDescription',
				minWidth : 150,
				flex : 1
			}, {
				text : 'Type / Sub-Type',
				dataIndex : 'fringeDescription2',
				flex : 1,
				minWidth : 150
			}, {
				text : 'Rate',
				dataIndex : 'fringeRate',
				align : 'right',
				flex : 1,
				minWidth : 100 ,
				renderer : Ext.util.Format.numberRenderer('0.000000'),
				editor : {
					xtype : 'customnumberfield',
					decimalPrecision : 6,
					allowBlank : false,
					minValue : 0
				}
			}, {
				text : 'Calc By',
				dataIndex : 'calculatedBy',
				align : 'right',
				//renderer : 'comboValueRenderer',
				flex : 1,
				minWidth : 100,
				editor : {
					xtype : 'combo',
					valueField : 'calculatedBy',
					displayField : 'calculatedBy',
					queryMode : 'local',
					bind : {
						store : '{calculatedByComboList}'
					}
				}
			}, {
				text : 'Quantity',
				dataIndex : 'fringeQuantity',
				align : 'right',
				flex : 1,
				minWidth : 100,
				renderer : Ext.util.Format.numberRenderer('0.0000'),
				editor : {
					xtype : 'customnumberfield',
					decimalPrecision : 4,
					allowBlank : false,
					minValue : 0
				}
			}, {
				text : 'Total',
				dataIndex : 'fringeAmount',
				align : 'right',
				flex : 1,
				minWidth : 150,
				renderer : Ext.util.Format.numberRenderer('0.00'),
				editor : {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					allowBlank : false,
					minValue : 0
				}
			} ];
		} else {
			fringeColumns = [ {
				xtype : 'rownumberer',
				width : 40,
				resizable : true
			}, {
				text : 'Timecard Fring Id',
				dataIndex : 'timecardFringeId',
				hidden : true,
				minWidth : 150,
				flex : 1
			}, {
				text : 'Contract / Union',
				dataIndex : 'fringeDescription',
				minWidth : 150,
				flex : 1
			}, {
				text : 'Type / Sub-Type',
				dataIndex : 'fringeDescription2',
				flex : 1,
				minWidth : 150
			}, {
				text : 'Amount',
				dataIndex : 'fringeAmount',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				flex : 1,
				minWidth : 150
			} ];
		}
		fringeGrid.reconfigure(null , fringeColumns);
	},
	getFloatValue : function(value) {
		if(Ext.isEmpty(value)) {
			return 0;
		} else {
			return parseFloat(value);
		}
		
	},
	comboValueRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var editor = metaData.column.getEditor();
		var comboStore = editor.getStore();
		var selectedRecord = comboStore.findRecord(metaData.column.dataIndex, value);
		if(selectedRecord != null) {
			return selectedRecord.get(editor.displayField);
		} else {
			return "";
		}
	}
});