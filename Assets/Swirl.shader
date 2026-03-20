Shader "Unlit/Swirl"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _SecondTex ("Texture", 2D) = "white" {} // Second image
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                UNITY_FOG_COORDS(1)
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _SecondTex; // Second image

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                UNITY_TRANSFER_FOG(o,o.vertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 col;
                // apply fog
                UNITY_APPLY_FOG(i.fogCoord, col);

                float PI = 3.14159265f; // Store pi for later calculations
                float c = (sin(_Time.y + PI / 2.0f) + 1.0f) * 0.5f; // Fading formula shifted by pi / 2 to make image visible at a better time
                float shiftedx = i.uv.x - 0.5f; // Store x coordinate shifted 0.5 to the left
                float shiftedy = i.uv.y - 0.5f; // Store y coordinate shifted 0.5 down
                float radius = sqrt((shiftedx * shiftedx) + (shiftedy * shiftedy)); // Store radius relative to shifted coordinates
                float angle = atan2(shiftedy, shiftedx); // Store angle towards shifted coordinates
                angle = angle + sin(_Time.y) * radius * 10.0f; // Get new angle towards new point based on time
                i.uv.x = 0.5f + radius * cos(angle); // Calculate new x coordinate based on new angle and shift back the 0.5
                i.uv.y = 0.5f + radius * sin(angle); // Calculate new y coordinate based on new angle and shift back the 0.5
                fixed4 colA = tex2D(_MainTex, i.uv); // Show first image swirling
                fixed4 colB = tex2D(_SecondTex, i.uv); // Show second image swirling
                col = (colA * c) + (colB * (1.0f - c)); // Fades one image to the other over time
                return col;
            }
            ENDCG
        }
    }
}
