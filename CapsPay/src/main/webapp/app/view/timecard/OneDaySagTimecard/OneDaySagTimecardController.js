/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.OneDaySagTimecard.OneDaySagTimecardController', {
					extend : 'Ext.app.ViewController',
					alias : 'controller.onedaysagtimecard-viewctrl',
					requires : ['Ext.data.Store', 'CapsPay.view.timecard.expense.Expense',
					            'CapsPay.view.timecard.RulesWindow' ,
					            'CapsPay.view.timecard.deduction.Deduction',
					            'CapsPay.view.timecard.fringe.Fringe'
					            ],          
					
		            loadSagOrExtraExistingTimecard : function(timecardHeaderId, timecardType) {
		            	
		            },
		            
		            onLookUpBtnClick : function(btn) {
		            	var me = this;
		            	me.loadEorEmployeeList();
		            },
		            
		            onEnterKeyPressed : function(field, e) {
						var me = this;
						if (e.getKey() == e.ENTER) {
							me.loadEorEmployeeList();
						}
					},
					
					loadEorEmployeeList : function() {
						var me = this;
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var searchType = "SSN";
						var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
						if(searchType == "SSN") {
							var ssn = me.lookupReference('txtSSN').getValue();
							ssn = ssn.replace(/-/g, "");
							var regExp = /^\d{9}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
								me.lookupReference('txtSSN').focus();
								return ;
							}
							params.searchBy = ssn;
							me.getEorEmployeeList(params, ssn);
						}
					},
					getEorEmployeeList : function(params, ssn) {
						var me = this;
						var eorEmployeeSearchList = me.getStore('eorEmpolyeeSearchList');
						eorEmployeeSearchList.getProxy().setExtraParams(params);
						eorEmployeeSearchList.load(function(records,operation,success) {
							if (success) {
								Ext.MessageBox.hide();
								if (eorEmployeeSearchList.getCount() == 0) {
									Helper.showMessage('No Employee','No Employee with this SSN ' + ssn  + '.',null,Ext.MessageBox.ERROR);
									me.lookupReference('txtSSN').focus();
								} else if(eorEmployeeSearchList.getCount() == 1) {
									var selectedRecord = eorEmployeeSearchList.getAt(0);
									//populate the defaults for this employee
									me.getSagTimecardDefaultsSettingBySsn(selectedRecord);
								}
							}
							
						});
					},
					
					getSagTimecardDefaultsSettingBySsn : function(selectedRecord) {
						
					},
					
					getFloatValue : function(value) {
						if(Ext.isEmpty(value)) {
							return 0;
						} else {
							return parseFloat(value);
						}
						
					}
					
					
				});
