CREATE TABLE user_purchese_totals(
  id_user SERIAL PRIMARY KEY,
  purchase_count INTEGER,
  total_quantity INTEGER
);
INSERT INTO user_purchese_totals(
  id_user,
  purchase_count,
  total_quantity
)
SELECT
  id_user,
  COUNT(*),
  SUM(quantity_purchase)
FROM purchases
GROUP BY id_user;

CREATE FUNCTION update_purchase_totals()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO user_purchese_totals VALUES(
      NEW.id_user, 1, NEW.quantity_purchase
    )
    ON CONFLICT(id_user)
    DO UPDATE SET
      purchase_count = user_purchese_totals.purchase_count+1,
      total_quantity = user_purchese_totals.total_quantity = NEW.quantity_purchase;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE user_purchese_totals SET
      purchase_count = user_purchese_totals.purchase_count-1,
      total_quantity = total_quantity - OLD.quantity_purchase WHERE id_user = OLD.id_user;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER insert_purchase
AFTER INSERT ON purchases
FOR EACH ROWS
EXECUTE FUNCTION update_purchase_totals();

/*
добавить чето в таблицу и после делита удалить чето из таблицы и потом вывести *
*/

CREATE TRIGGER delete_purchase
AFTER DELETE ON purchases
FOR EACH ROWS
EXECUTE FUNCTION update_purchase_totals();
