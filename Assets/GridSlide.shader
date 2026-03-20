Shader "Unlit/GridSlide"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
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

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                UNITY_TRANSFER_FOG(o,o.vertex);
                return o;
            }

            float quadrant (float xCoordinate, float yCoordinate, float halfwayx, float halfwayy) { // Splits into quadrants based on coordinates
                if (xCoordinate < halfwayx && yCoordinate > halfwayy || xCoordinate > halfwayx && yCoordinate < halfwayy) { // If relatively on top left or bottom right, return 1.0f
                    return 1.0f;
                }
                else { // Returns 2.0f if relatively on bottom left or top right
                    return 2.0f;
                }
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // sample the texture
                fixed4 col = tex2D(_MainTex, i.uv);
                // apply fog
                UNITY_APPLY_FOG(i.fogCoord, col);

                float coordinates; // Determines what direction to move towards first using coordinates
                if (i.uv.x > 0.5f) { // Split into quadrants based on coordinates
                    if (i.uv.y > 0.5f) {
                        coordinates = quadrant(i.uv.x, i.uv.y, 0.75f, 0.75f);
                    }
                    else {
                        coordinates = quadrant(i.uv.x, i.uv.y, 0.75f, 0.25f);
                    }
                }
                else {
                    if (i.uv.y > 0.5f) {
                        coordinates = quadrant(i.uv.x, i.uv.y, 0.25f, 0.75f);
                    }
                    else {
                        coordinates = quadrant(i.uv.x, i.uv.y, 0.25f, 0.25f);
                    }
                }
                float movement = floor(_Time.y % 4); // Uses time to tell where to move
                if (coordinates <= 1.0f) { // If determined to be on relative top left or bottom right, this will begin by moving towards the right
                    switch (movement) { // Split movement into 4 phases based on time
                        case 0.0f: // First phase
                            i.uv = frac(float2(-0.25, 0) * frac(_Time.y) + i.uv); // Move to the right over time
                            break;
                        case 1.0f: // Second phase
                            i.uv = frac(float2(-0.25, 0) + i.uv); // Keep being shifted 0.25 to the right from previous phase
                            i.uv = frac(float2(0, -0.25) * frac(_Time.y) + i.uv); // Move up over time
                            break;
                        case 2.0f: // Third phase
                            i.uv = frac(float2(-0.25, -0.25) + i.uv); // Keep being shifted 0.25 to the right and 0.25 up from previous phase
                            i.uv = frac(float2(0.25, 0) * frac(_Time.y) + i.uv); // Move to the left over time
                            break;
                        case 3.0f: // Fourth phase
                            i.uv = frac(float2(0, -0.25) + i.uv); // Keep being shifted 0.25 up from previous phase
                            i.uv = frac(float2(0, 0.25) * frac(_Time.y) + i.uv); // Move down over time
                            break;
                    }
                }
                else { // If determined to be on relative bottom left or top right, this will begin by moving towards the left
                    switch (movement) { // Split movement into 4 phases based on time
                        case 0.0f: // First phase
                            i.uv = frac(float2(0.25, 0) * frac(_Time.y) + i.uv); // Move to the left over time
                            break;
                        case 1.0f: // Second phase
                            i.uv = frac(float2(0.25, 0) + i.uv); // Keep being shifted 0.25 to the left from previous phase
                            i.uv = frac(float2(0, 0.25) * frac(_Time.y) + i.uv); // Move down over time
                            break;
                        case 2.0f: // Third phase
                            i.uv = frac(float2(0.25, 0.25) + i.uv); // Keep being shifted 0.25 to the left and 0.25 down from previous phase
                            i.uv = frac(float2(-0.25, 0) * frac(_Time.y) + i.uv); // Move to the right over time
                            break;
                        case 3.0f: // Fourth phase
                            i.uv = frac(float2(0, 0.25) + i.uv); // Keep being shifted 0.25 down from previous phase
                            i.uv = frac(float2(0, -0.25) * frac(_Time.y) + i.uv); // Move up over time
                            break;
                    }
                }
                col = tex2D(_MainTex, i.uv); // Show image movement
                return col;
            }
            ENDCG
        }
    }
}
