package com.onlyk.tvhome.cards.example;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * Минимальный модуль-дополнение для лончера: пустой экран с подсказкой.
 *
 * Задача шаблона — показать, как завести своё приложение рядом с лончером: без зависимостей,
 * без интернета, только стандартные View. Скопируйте пакет и класс, замените содержимое
 * onCreate() своей карточкой.
 */
public class ExampleCardActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        root.setBackgroundColor(Color.parseColor("#101013"));
        root.setPadding(dp(48), dp(48), dp(48), dp(48));

        TextView title = new TextView(this);
        title.setText("Example Card");
        title.setTextColor(Color.WHITE);
        title.setTextSize(30);
        title.setGravity(Gravity.CENTER);
        root.addView(title);

        TextView hint = new TextView(this);
        hint.setText("Модуль установлен и виден в лончере.\nНажмите НАЗАД, чтобы вернуться на Home.");
        hint.setTextColor(Color.parseColor("#B8B8C0"));
        hint.setTextSize(15);
        hint.setGravity(Gravity.CENTER);
        hint.setPadding(0, dp(16), 0, 0);
        root.addView(hint);

        setContentView(root);

        // D-pad: любое нажатие OK/назад возвращает на домашний экран.
        root.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
            }
        });
        root.setFocusable(true);
        root.requestFocus();
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }
}