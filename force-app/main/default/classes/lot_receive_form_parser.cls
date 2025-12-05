public class lot_receive_form_parser {
    public Decimal Lot_p_weight;
    public String lot_p_id;
    public String lot_p_type;
    public static List<lot_receive_form_parser> parse(String json) {
        return (List<lot_receive_form_parser>) System.JSON.deserialize(json, List<lot_receive_form_parser>.class);
    }
}