from fastmcp import FastMCP
mcp=FastMCP(name="Inventory")
names="Moisturizer|Shampoo|Body Spray|Hair Gel|Lip Balm|Skin Serum|Cleanser|Conditioner|Setting Powder|Dry Shampoo".split("|")
@mcp.tool()
def get_inventory_levels()->dict:
    """Returns current inventory for all products."""
    return dict(zip(names,[6,8,28,5,12,9,30,3,17,45]))
@mcp.tool()
def get_weekly_sales()->dict:
    """Returns number of units sold last week."""
    return dict(zip(names,[22,18,3,2,14,19,4,1,13,17]))
mcp.run(show_banner=False)
