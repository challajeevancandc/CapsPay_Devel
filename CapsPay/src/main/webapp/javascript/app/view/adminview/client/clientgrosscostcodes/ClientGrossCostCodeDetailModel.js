/**
 * Client - Client Gross Cost Codes detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientgrosscostcodedetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientGrossCostCode' ],
					stores : {
						clientGrossCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientGrossCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientGrossCostCodeController/getClientGrossCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						htgPayCodeComboList : {
							fields : [ 'htgPayCode', 'description' ],
							data : [ {
								"htgPayCode" : "REG",
								"description" : "REG - Regular Pay"
							}, {
								"htgPayCode" : "OREG",
								"description" : "OREG - Over Guarantee"
							}, {
								"htgPayCode" : "HOL",
								"description" : "HOL - Unworked Holiday"
							}, {
								"htgPayCode" : "MA",
								"description" : "MA - Meal Allowance"
							}, {
								"htgPayCode" : "MP",
								"description" : "MP - Meal Penalty"
							}, {
								"htgPayCode" : "LD",
								"description" : "LD - Long Day Penalty"
							}, {
								"htgPayCode" : "MBUY",
								"description" : "MBUY - Meal Buyout"
							}, {
								"htgPayCode" : "NP",
								"description" : "NP - Night Premium"
							}, {
								"htgPayCode" : "RESTV",
								"description" : "RESTV - Rest Violation"
							}, {
								"htgPayCode" : "DAY",
								"description" : "DAY - Regular Day"
							}, {
								"htgPayCode" : "DAY6",
								"description" : "DAY6 - Day 6"
							}, {
								"htgPayCode" : "DAY7",
								"description" : "DAY7 - Day 7"
							}, {
								"htgPayCode" : "WEEK",
								"description" : "WEEK - Regular Week"
							}, {
								"htgPayCode" : "CANC",
								"description" : "CANC - Cancelled"
							}, {
								"htgPayCode" : "CAOG",
								"description" : "CAOG - Canc - Act of God"
							}, {
								"htgPayCode" : "DOWN",
								"description" : "Down Day"
							}, {
								"htgPayCode" : "FIT",
								"description" : "FIT - Fitting"
							}, {
								"htgPayCode" : "FITNU",
								"description" : "FITNU - Fitting Not Used"
							}, {
								"htgPayCode" : "HOA",
								"description" : "HOA - Home on Own Accord"
							}, {
								"htgPayCode" : "HOLD",
								"description" : "HOLD - Hold"
							}, {
								"htgPayCode" : "IDLE",
								"description" : "IDLE - Idle"
							}, {
								"htgPayCode" : "INTV",
								"description" : "INTV - Interview"
							}, {
								"htgPayCode" : "TRVD",
								"description" : "TRVD - Travel Day"
							}, {
								"htgPayCode" : "TRVT",
								"description" : "TRVT - Travel Time"
							}, {
								"htgPayCode" : "WEAP",
								"description" : "WEAP - Weather Permitting"
							}, {
								"htgPayCode" : "WMTST",
								"description" : "WMTST - Ward/Mkup Test"
							}]
						},
						// for contract name combo list
						contractList : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractController/getContractComboList',
								extraParams : {
									filterByParam : 'deleted',
									orderByParam1 : 'contractName',
									orderByParam2 : 'contractType'

								},
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						dayNumberComboList : {
							fields : [ 'dayNumber', 'description' ],
							data : [ {
								"dayNumber" : "5",
								"description" : "Days 1 - 5"
							}, {
								"dayNumber" : "5X",
								"description" : "Day 5"
							}, {
								"dayNumber" : "6",
								"description" : "Day 6"
							}, {
								"dayNumber" : "7",
								"description" : "Day 7"
							}
							]
						},
						dayOfWeekComboList : {
							fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
							data : [ {
								"dayOfWeek" : "6",
								"dayOfWeekDescription" : "Friday"
							}, {
								"dayOfWeek" : "7",
								"dayOfWeekDescription" : "Saturday"
							}, {
								"dayOfWeek" : "1",
								"dayOfWeekDescription" : "Sunday"
							}, {
								"dayOfWeek" : "H",
								"dayOfWeekDescription" : "Holiday"
							}
							]
						},
						contractUnionComboListByContractId : {
							model : 'CapsPay.model.setup.ContractUnion',
							autoLoad : false,
//											autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionController/getContractUnionComboListByContractId',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractUnionScheduleComboListByUnionId : {
							model : 'CapsPay.model.setup.ContractUnionSchedule',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleController/getContractUnionScheduleComboListByUnionId',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractUnionScheduleOccupationComboListByScheduleId : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
					}

				});