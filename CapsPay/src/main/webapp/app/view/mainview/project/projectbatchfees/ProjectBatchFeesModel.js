/**
 * Project - ProjectBatchFees viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.project-projectbatchfees-viewmodel',
					requires : [ 'CapsPay.model.project.ProjectBatchFees' ],
					stores : {
						projectBatchFeesList : {
							model : 'CapsPay.model.project.ProjectBatchFees',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'projectBatchFeeController/getProjectBatchFeeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						feeTypeComboList : {
							model : 'CapsPay.model.setup.FeeType',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'feeTypeController/getFeeTypeComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}

				}
);