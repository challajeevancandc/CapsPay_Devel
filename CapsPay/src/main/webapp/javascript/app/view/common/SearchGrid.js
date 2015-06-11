/**
 * This view/class is used provide search functionality in grid
 * @author kshahu
 */

Ext.define('CapsPay.view.common.SearchGrid',{
	extend:'Ext.grid.Panel',
	xtype:'searchgrid',
	requires:['Ext.grid.Panel','CapsPay.util.Searching'],
	/*Configurable properties*/
	gridSearchEnabled:true,
	gridMode:'local',
	minChars:2,
	searchTbPos:'top',
	searchTextDisplay:'Search...', //to display empty text in search field
	/*end*/
	initComponent:function(){
		var me=this;
		if(me.gridSearchEnabled){
			me.features = [{
				        ftype: 'searching',
			            minChars: me.minChars,
			            mode: me.gridMode,
			            position:me.searchTbPos,
			            searchTextDisplay:me.searchTextDisplay
			            	}];
		}
		me.callParent();
		
	}
});