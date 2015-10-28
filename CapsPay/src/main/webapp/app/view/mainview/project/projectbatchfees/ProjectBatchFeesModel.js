/**
 * Project - ProjectBatchFees viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-projectbatchfees-viewmodel',
	requires : [ 'CapsPay.model.project.ProjectBatchFees'],
	stores : {
		projectBatchFeesList : {
			model : 'CapsPay.model.project.ProjectBatchFees',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		feeTypeList : {
			model : 'CapsPay.model.project.ProjectBatchFees',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});