/**
 * This class is the view model for the AccruedFringes view of client section in
 * main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-accruedfringes-viewmodel',
	requires : [ 'CapsPay.model.client.AccruedFringes' ],
	stores : {
/*		accruedFringesList : {
			model : 'CapsPay.model.client.AccruedFringes',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'accruedFringeController/getAccruedFringeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},*/
		accruedFringesList : {
			model : 'CapsPay.model.client.AccruedFringes',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'clientName',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'accruedFringeController/getAccruedFringeList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'dataList',
					totalProperty : 'dataTotals'
				}
			}
		},
			
		// Fringe Type and sub type combo list
		fringeTypeList : {
			model : 'CapsPay.model.rules.FringeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'fringeTypeController/getFringeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});