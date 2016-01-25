/**
 * Timecard Fringe view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.FringeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-fringe-viewctrl',
	timecardHeaderId : null,
	parentViewController : null,
	modifiedRecords : [],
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
					if(btn == "Yes") {
						me.getFringeList(1);
					}
				}

			});
		} else {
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
					if(btn == "Yes") {
						me.getFringeList(0);
					}
				}

			});
		} else {
			me.getFringeList(0);
		}
	},
	getFringeList : function(isDays) {
		var me = this;
		if(me.timecardHeaderId != null && me.timecardHeaderId >= 0) {
			var extraParams = {
					'timecardHeaderId' : me.timecardHeaderId ,
					'isShowFringesByDay' : isDays,
					'isShowEmployeeFringes' : 0
			};
			var fringeListStore = me.getStore('timecardFringeList');
			fringeListStore.getProxy().setExtraParams(extraParams);
			fringeListStore.load();
		}
	},
	onFringeEditBtnClick : function(btn, pressed, eOpts) {
		var me = this;
		if(pressed) {
			btn.setText("Save Edit");
			me.reconfigureFringeGrid(true);
		} else {
			btn.setText("Edit");
			if(me.modifiedRecords.length == 0) {
				Helper.showMessage("Info", "No Fringes have been changed.", null, Ext.MessageBox.INFO);
				return;
			} else {
				var noOfModifiedRecords = me.lookupReference('timecardFringeGrid').getStore().getModifiedRecords();
				for(var i = 0 ; i < noOfModifiedRecords.length; i++) {
					me.modifiedRecords.push(noOfModifiedRecords.getAt(i).getData());
				}
				me.saveFringeData();
				me.reconfigureFringeGrid(false);
			}
		}
	},
	
	saveFringeData : function() {
		var me = this;
		me.modifiedRecords = [];
		alert("saveFringeData");
		// write code here to save the fringe data
	},
	
	reconfigureFringeGrid : function(isEdit) {
		var me = this;
		var fringeGrid = me.lookupReference('timecardFringeGrid');
		var fringeColumns = {};
		if(isEdit) {
			fringeGrid.on("edit",function(editor , e) {
				if(e.field == "fringeRate") {
					var newValue = parseFloat(e.value).toFixed(6);
					var oldValue = parseFloat(e.originalValue ).toFixed(6);
					if(newValue == oldValue) {
						return ;
					}
					var totalAmount = (newValue*parseFloat(e.record('fringeQuantity')).toFixed(4));
					e.record.set("fringeAmount", parseFloat(totalAmount).toFixed(2));
					e.record.set("fringeRate", parseFloat(newValue));
				} else if(e.field == "calculatedBy") {
					var newValue = e.value;
					var oldValue = e.originalValue;
					if(newValue == oldValue) {
						return ; // no changes
					}
					e.record.set("calculatedBy", newValue);
				} else if(e.field == "fringeQuantity") {
					var newValue = parseFloat(e.value).toFixed(4);
					var oldValue = parseFloat(e.originalValue ).toFixed(4);
					if(newValue == oldValue) {
						return ; // no changes
					}
					var totalAmount = (newValue*parseFloat(e.record('fringeRate')).toFixed(2));
					e.record.set("fringeAmount", parseFloat(totalAmount).toFixed(2));
					e.record.set("fringeQuantity", parseFloat(newValue).toFixed(4));
				} else if(e.field == "fringeAmount") {
					var newValue = parseFloat(e.value).toFixed(2);
					var oldValue = parseFloat(e.originalValue ).toFixed(2);
					if(newValue == oldValue) {
						return ; // no changes
					}
					var totalAmount = (newValue/parseFloat(e.record('fringeRate')).toFixed(2));
					e.record.set("fringeQuantity", parseFloat(totalAmount).toFixed(2));
					e.record.set("fringeAmount", parseFloat(newValue).toFixed(2));
				}
			});
			fringeColumns = [ {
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
				flex : 1,
				minWidth : 100,
				editor : {
					xtype : 'combo',
					valueField : 'paramValue',
					displayField : 'paramDescription',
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
				editor : {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					allowBlank : false,
					minValue : 0
				}
			} ];
		} else {
			fringeColumns = [ {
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
				flex : 1,
				minWidth : 150
			} ];
		}
		fringeGrid.reconfigure(null , fringeColumns);
	}
});