

Ext.define('CapsPay.model.NavigationMenuList',{
	extend:'Ext.data.TreeModel',
	fields:[
	        {name:'text'},
	        {name:'leaf'},
	        {name:'iconCls'}
	        ],
	        proxy: {
	            type: 'ajax',
	            url:CapsPay.util.Helper.getServicePath()+'MenuList.json',//'resources/data/MenuList.json',
	            reader: {
	                type: 'json',
	                rootProperty: 'children'
	            }
	        }
	
});