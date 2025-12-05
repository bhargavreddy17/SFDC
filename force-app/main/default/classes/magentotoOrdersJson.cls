public class magentotoOrdersJson{

    public class Parent_item_Z {
        public Integer amount_refunded;
        public String applied_rule_ids;
        public Integer base_amount_refunded;
        public Integer base_discount_amount;
        public Integer base_discount_invoiced;
        public Integer base_discount_tax_compensation_amount;
        public Integer base_original_price;
        public Integer base_price;
        public Integer base_price_incl_tax;
        public Integer base_row_invoiced;
        public Integer base_row_total;
        public Integer base_row_total_incl_tax;
        public Integer base_tax_amount;
        public Integer base_tax_invoiced;
        public String created_at;
        public Integer discount_amount;
        public Integer discount_invoiced;
        public Integer discount_percent;
        public Integer free_shipping;
        public Integer discount_tax_compensation_amount;
        public Integer is_qty_decimal;
        public Integer is_virtual;
        public Integer item_id;
        public String name;
        public Integer no_discount;
        public Integer order_id;
        public Integer original_price;
        public Integer price;
        public Integer price_incl_tax;
        public Integer product_id;
        public String product_type;
        public Integer qty_canceled;
        public Integer qty_invoiced;
        public Integer qty_ordered;
        public Integer qty_refunded;
        public Integer qty_shipped;
        public Integer quote_item_id;
        public Integer row_invoiced;
        public Integer row_total;
        public Integer row_total_incl_tax;
        public Integer row_weight;
        public String sku;
        public Integer store_id;
        public Integer tax_amount;
        public Integer tax_invoiced;
        public Integer tax_percent;
        public String updated_at;
        public Integer weight;
        public Integer parent_item_id;
        public Parent_item parent_item;
    }

    public class Payment {
        public Object account_status;
        public List<String> additional_information;
        public Integer amount_ordered;
        public Integer base_amount_ordered;
        public Integer base_shipping_amount;
        public Object cc_last4;
        public Integer entity_id;
        public String method;
        public Integer parent_id;
        public Integer shipping_amount;
    }

    public class Status_histories {
    }

    public class Parent_item_Y {
        public Integer amount_refunded;
        public String applied_rule_ids;
        public Integer base_amount_refunded;
        public Integer base_discount_amount;
        public Integer base_discount_invoiced;
        public Integer base_discount_tax_compensation_amount;
        public Integer base_original_price;
        public Integer base_price;
        public Integer base_price_incl_tax;
        public Integer base_row_invoiced;
        public Integer base_row_total;
        public Integer base_row_total_incl_tax;
        public Integer base_tax_amount;
        public Integer base_tax_invoiced;
        public String created_at;
        public Integer discount_amount;
        public Integer discount_invoiced;
        public Integer discount_percent;
        public Integer free_shipping;
        public Integer discount_tax_compensation_amount;
        public Integer is_qty_decimal;
        public Integer is_virtual;
        public Integer item_id;
        public String name;
        public Integer no_discount;
        public Integer order_id;
        public Integer original_price;
        public Integer price;
        public Integer price_incl_tax;
        public Integer product_id;
        public String product_type;
        public Integer qty_canceled;
        public Integer qty_invoiced;
        public Integer qty_ordered;
        public Integer qty_refunded;
        public Integer qty_shipped;
        public Integer quote_item_id;
        public Integer row_invoiced;
        public Integer row_total;
        public Integer row_total_incl_tax;
        public Integer row_weight;
        public String sku;
        public Integer store_id;
        public Integer tax_amount;
        public Integer tax_invoiced;
        public Integer tax_percent;
        public String updated_at;
        public Integer weight;
    }

    public String applied_rule_ids;
    public String base_currency_code;
    public Integer base_discount_amount;
    public Integer base_grand_total;
    public Integer base_discount_tax_compensation_amount;
    public Integer base_shipping_amount;
    public Integer base_shipping_discount_amount;
    public Integer base_shipping_incl_tax;
    public Integer base_shipping_tax_amount;
    public Integer base_subtotal;
    public Integer base_subtotal_incl_tax;
    public Integer base_tax_amount;
    public Integer base_total_due;
    public Integer base_to_global_rate;
    public Integer base_to_order_rate;
    public Integer billing_address_id;
    public String created_at;
    public String customer_email;
    public String customer_firstname;
    public Integer customer_group_id;
    public String customer_id;
    public Integer customer_is_guest;
    public String customer_lastname;
    public Integer customer_note_notify;
    public Integer discount_amount;
    public Integer email_sent;
    public Integer entity_id;
    public String global_currency_code;
    public Integer grand_total;
    public Integer discount_tax_compensation_amount;
    public String increment_id;
    public Integer is_virtual;
    public String order_currency_code;
    public String protect_code;
    public Integer quote_id;
    public Integer shipping_amount;
    public String shipping_description;
    public Integer shipping_discount_amount;
    public Integer shipping_discount_tax_compensation_amount;
    public Integer shipping_incl_tax;
    public Integer shipping_tax_amount;
    public String state;
    public String status;
    public String store_currency_code;
    public Integer store_id;
    public String store_name;
    public Integer store_to_base_rate;
    public Integer store_to_order_rate;
    public Integer subtotal;
    public Integer subtotal_incl_tax;
    public Integer tax_amount;
    public Integer total_due;
    public Integer total_item_count;
    public Integer total_qty_ordered;
    public String updated_at;
    public Integer weight;
    public List<Items> items;
    public Billing_address billing_address;
    public Payment payment;
    public List<Status_histories> status_histories;
    public Extension_attributes extension_attributes;

    public class Extension_attributes {
        public List<Shipping_assignments> shipping_assignments;
    }

    public class Total {
        public Integer base_shipping_amount;
        public Integer base_shipping_discount_amount;
        public Integer base_shipping_incl_tax;
        public Integer base_shipping_tax_amount;
        public Integer shipping_amount;
        public Integer shipping_discount_amount;
        public Integer shipping_discount_tax_compensation_amount;
        public Integer shipping_incl_tax;
        public Integer shipping_tax_amount;
    }

    public class Shipping_assignments {
        public Shipping shipping;
        public List<Parent_item_Z> items;
    }

    public class Items {
        public string sfdc_id;
        public Integer amount_refunded;
        public String applied_rule_ids;
        public Integer base_amount_refunded;
        public Integer base_discount_amount;
        public Integer base_discount_invoiced;
        public Integer base_discount_tax_compensation_amount;
        public Integer base_original_price;
        public Integer base_price;
        public Integer base_price_incl_tax;
        public Integer base_row_invoiced;
        public Integer base_row_total;
        public Integer base_row_total_incl_tax;
        public Integer base_tax_amount;
        public Integer base_tax_invoiced;
        public String created_at;
        public Integer discount_amount;
        public Integer discount_invoiced;
        public Integer discount_percent;
        public Integer free_shipping;
        public Integer discount_tax_compensation_amount;
        public Integer is_qty_decimal;
        public Integer is_virtual;
        public Integer item_id;
        public String name;
        public Integer no_discount;
        public Integer order_id;
        public Integer original_price;
        public Integer price;
        public Integer price_incl_tax;
        public Integer product_id;
        public String product_type;
        public Integer qty_canceled;
        public Integer qty_invoiced;
        public Integer qty_ordered;
        public Integer qty_refunded;
        public Integer qty_shipped;
        public Integer quote_item_id;
        public Integer row_invoiced;
        public Integer row_total;
        public Integer row_total_incl_tax;
        public Integer row_weight;
        public String sku;
        public Integer store_id;
        public Integer tax_amount;
        public Integer tax_invoiced;
        public Integer tax_percent;
        public String updated_at;
        public Integer weight;
        public Integer parent_item_id;
        public Parent_item parent_item;
    }

    public class Shipping {
        public Billing_address address;
        public String method;
        public Total total;
    }

    public class Billing_address {
        public String address_type;
        public String city;
        public String country_id;
        public String email;
        public Integer entity_id;
        public String firstname;
        public String lastname;
        public Integer parent_id;
        public String postcode;
        public String region;
        public String region_code;
        public Integer region_id;
        public List<String> street;
        public String telephone;
    }

    public class Parent_item {
        public Integer amount_refunded;
        public String applied_rule_ids;
        public Integer base_amount_refunded;
        public Integer base_discount_amount;
        public Integer base_discount_invoiced;
        public Integer base_original_price;
        public Integer base_price;
        public Integer base_price_incl_tax;
        public Integer base_row_invoiced;
        public Integer base_row_total;
        public Integer base_row_total_incl_tax;
        public Integer base_tax_amount;
        public Integer base_tax_invoiced;
        public String created_at;
        public Integer discount_amount;
        public Integer discount_invoiced;
        public Integer discount_percent;
        public Integer free_shipping;
        public Integer is_qty_decimal;
        public Integer is_virtual;
        public Integer item_id;
        public String name;
        public Integer no_discount;
        public Integer order_id;
        public Integer original_price;
        public Integer price;
        public Integer price_incl_tax;
        public Integer product_id;
        public String product_type;
        public Integer qty_canceled;
        public Integer qty_invoiced;
        public Integer qty_ordered;
        public Integer qty_refunded;
        public Integer qty_shipped;
        public Integer quote_item_id;
        public Integer row_invoiced;
        public Integer row_total;
        public Integer row_total_incl_tax;
        public Integer row_weight;
        public String sku;
        public Integer store_id;
        public Integer tax_amount;
        public Integer tax_invoiced;
        public String updated_at;
        public Integer weight;
    }

    
    public static magentotoOrdersJson parse(String json) {
        return (magentotoOrdersJson) System.JSON.deserialize(json, magentotoOrdersJson.class);
    }
}