/**
 * Eor - Void / Adjustments viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.eor-voidadjustment-viewmodel',
					requires : [ 'CapsPay.model.eor.VoidAdjustment' ],
					stores : {
						voidAdjustmentList : {
							model : 'CapsPay.model.eor.VoidAdjustment',
							autoLoad : false,
							autoDestroy : true,
							pageSize : 100,
							startIndex : 0,
							remoteFilter : false,
							proxy : {
								type : 'ajax',
								url : 'voidAdjustmentController/getVoidAdjustmentList',
								simpleSortMode : true,
								startParam : 'startIndex',
								limitParam : 'pageSize',
								actionMethods : {
									read : 'GET'
								},
								jsonData : true,
								reader : {
									type : 'json',
									rootProperty : 'data',
									totalProperty : 'total'
								}
							}
						},
						projectList : {
							model : 'CapsPay.model.eor.VoidAdjustment',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'projectController/getProjectHeaderComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						bankAccountList : {
							model : 'CapsPay.model.eor.VoidAdjustment',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'bankAccountController/getBankAccountComboListAP',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},

						// For Adjustment Combo List
						adjustmentTypeComboList : {
							fields : [ 'adjustmentId', 'valueAdjustment' ],
							data : [
									{
										"adjustmentId" : "CUSTOMER_VOID",
										"valueAdjustment" : "Create customer void - No Adustment"
									},
									{
										"adjustmentId" : "CREDIT_DEBIT",
										"valueAdjustment" : "Create Customer Credit/Debit Adjustment"
									},
									{
										"adjustmentId" : "REISSUE_CHECK",
										"valueAdjustment" : "Create Void-Reissue Check Adjustment - just voids the check(s) and creates replacements"
									},
									{
										"adjustmentId" : "WRONG_EMPLOYEE",
										"valueAdjustment" : "Paid wrong eor-employee - Credit/Debit Adjustment to other eor-employee"
									},
									{
										"adjustmentId" : "WAGE_MOVE",
										"valueAdjustment" : "Wage Move/Merge employee records - No Adjustment - move all pay from one eor-employee to another"
									}
							// ...
							]
						},
						// for Employee Search Combo
						empSearchComboList : {
							fields : [ 'empSearch', 'empSearchParam' ],
							data : [ {
								"empSearch" : "idEmployee",
								"empSearchParam" : "Employee#"
							}, {
								"empSearch" : "SSN",
								"empSearchParam" : "SSN#"
							}, {
								"empSearch" : "SSN4LastName",
								"empSearchParam" : "Last 4 of SSN# + Last Name"
							}, {
								"empSearch" : "Names",
								"empSearchParam" : "Last Name, First Name"
							}, {
								"empSearch" : "Phone",
								"empSearchParam" : "Phone"
							}, {
								"empSearch" : "Corp",
								"empSearchParam" : "Corporation name"
							}, {
								"empSearch" : "CorpFedId",
								"empSearchParam" : "Corporation Federal ID"
							}
							// ...
							]
						},
						adjustmentBatchList : {
							model : 'CapsPay.model.eor.VoidAdjustment',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'voidAdjustmentController/getAdjustmentBatchList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}

				});